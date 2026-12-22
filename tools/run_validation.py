#!/usr/bin/env python3
"""Catalog-driven, opt-in local validation. Not an approval or acceptance gate."""
import argparse
from datetime import datetime, timezone
import fnmatch
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import signal
import stat
import subprocess
import sys
import time
import uuid

PROFILES = ("affected", "unit", "integration", "full", "extended")
CATALOG = "tests/validation_catalog.json"
HISTORICAL_BLOCKERS = {
    "tests/interface_metadata.py": "IF01 header-transition/hash exemptions and frozen Lua/TASKS proof; not a current regression command",
    "tools/check_dashboard.py": "Frozen Diagnostics hash reconstruction and unbounded historical Markdown scan; not current acceptance",
    "tools/check_guide_probe.py": "Frozen GP01 HEAD/index/TASKS/source/fixture identities; not a current regression command",
}
HISTORICAL_REPLACEMENTS = {
    "tests/interface_metadata.py": ["tools/check_current_structure.py", "tests/test_current_structure.py", "tools/check_diagnostics.py"],
    "tools/check_dashboard.py": ["tools/check_current_structure.py", "tests/test_current_structure.py", "tools/check_diagnostics.py"],
    "tools/check_guide_probe.py": ["tools/check_current_structure.py", "tests/test_current_structure.py", "tests/guide_probe.lua"],
}
CURRENT_CHECK = "tools/check_current_structure.py"
VENDOR = {
    "tests/vendor/luaunit/luaunit.lua": "150ed14606ea66c6a02b3142dde02bdf6d48764fcd2af6bf85bfecd7d98a7d0b",
    "tests/vendor/luaunit/LICENSE.txt": "9a32cabfba5e46a9c3a55cdb4961afc83206d14345e537756f83362664c82265",
}
LUA_ROOTS = ("CraftArmy", "CraftArmy_Diagnostics", "CraftArmy_GuideProbe", "tests")
STATIC_CODE = (
    "import importlib.util,pathlib; "
    "p=pathlib.Path('tools/run_validation.py'); "
    "s=importlib.util.spec_from_file_location('validation',p); "
    "m=importlib.util.module_from_spec(s); s.loader.exec_module(m); "
    "m.validate_foundation(pathlib.Path.cwd())"
)
ACTORS = ("user", "primary", "implementer", "verifier")
CODES = {"PASS": 0, "FAIL": 1, "BLOCKED": 2, "DRIFT": 3, "INTERRUPTED": 130}
COVERAGE = "Git-visible tracked and untracked paths only; sampled identities, not filesystem locks"
# One maintained document policy, shared by selection and current structural checks.
CURRENT_DOCUMENTS = (
    "PLAN.md", "TASKS.md", "README.md", "AGENTS.md", "docs/testing.md", "tools/README.md",
    "docs/dashboard/README.md", "docs/dashboard/schema.md", "docs/diagnostics/README.md",
    "docs/guides/guide-probe-validation.md", "docs/references/test-categorisation.md",
)


class Blocked(Exception):
    """A safe, public bookkeeping failure description (never raw child output)."""


def utc():
    return datetime.now(timezone.utc).isoformat()


def encoded(value):
    return (json.dumps(value, indent=2, sort_keys=True, ensure_ascii=True) + "\n").encode()


def digest(data):
    return hashlib.sha256(data).hexdigest()


def commands(manifest):
    return [{"id": name, "requested_argv": list(argv)} for name, argv in manifest]


def identity(manifest):
    return {"sha256": digest(encoded(commands(manifest))), "commands": commands(manifest)}


def checked_path(root, relative):
    """Check lexical containment and every existing component without resolving links."""
    rel = Path(relative)
    if (not isinstance(relative, str) or not relative or "\\" in relative or
            relative.startswith("-") or "\0" in relative or
            rel.as_posix() != relative or rel.is_absolute() or
            any(p in ("..", ".") for p in relative.split("/"))):
        raise Blocked("unsafe relative path")
    current = root
    for i, part in enumerate(rel.parts):
        current = current / part
        try:
            mode = current.lstat().st_mode
        except FileNotFoundError:
            # Even a missing leaf must not conceal a later unsafe component.
            continue
        if stat.S_ISLNK(mode):
            raise Blocked("symlink path rejected")
        if i < len(rel.parts) - 1 and not stat.S_ISDIR(mode):
            raise Blocked("non-directory ancestor rejected")
    return current


def input_stream(path):
    flags = os.O_RDONLY | getattr(os, "O_NOFOLLOW", 0) | getattr(os, "O_NONBLOCK", 0)
    if os.name == "posix":
        # Anchor every component: a replaced ancestor must not redirect a content read.
        absolute = Path(os.path.abspath(path))
        directory_flags = os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW
        directory_fd = os.open(absolute.anchor, directory_flags)
        try:
            for part in absolute.parts[1:-1]:
                next_fd = os.open(part, directory_flags, dir_fd=directory_fd)
                os.close(directory_fd)
                directory_fd = next_fd
            fd = os.open(absolute.name, flags, dir_fd=directory_fd)
        finally:
            os.close(directory_fd)
    else:
        checked_path(Path(path.anchor), str(path.relative_to(path.anchor)))
        fd = os.open(path, flags)
    stream = os.fdopen(fd, "rb")
    if not stat.S_ISREG(os.fstat(stream.fileno()).st_mode):
        stream.close()
        raise Blocked("unsupported file kind")
    return stream


def hash_file(path):
    h = hashlib.sha256()
    with input_stream(path) as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


EXCLUDED_COMPONENTS = frozenset((".git", ".venv", "venv", "node_modules", "wtf",
                                "savedvariables", "captures", "exports", "artifacts",
                                "backups", "tmp", "dist"))
EXCLUDED_NAMES = (".env", ".env.*", "*.env", "*.env.*", "*.pem", "*.key",
                  "credentials*.json", "secrets*.json")


def exclusion(name):
    parts = name.split("/")
    if any(part.lower() in EXCLUDED_COMPONENTS for part in parts):
        return "excluded directory component"
    if any(fnmatch.fnmatchcase(parts[-1].lower(), pattern) for pattern in EXCLUDED_NAMES):
        return "excluded potentially private basename"
    return None


def visible_inputs(root, *, _system=None):
    """Read-only Git names, not filesystem discovery or content certification."""
    system = _system or System()
    data = system.git(root, "ls-files", "-z", "--cached", "--others", "--exclude-standard")
    if data and not data.endswith(b"\0"):
        raise Blocked("malformed Git visibility inventory")
    return frozenset(os.fsdecode(p) for p in data.split(b"\0") if p)


def ignored_input(root, relative):
    """Distinguish ignored link targets from genuinely missing current inputs, name-only."""
    checked_path(root, relative)
    executable = System().which("git")
    if not executable:
        raise Blocked("missing executable: git")
    result = subprocess.run([executable, "check-ignore", "--no-index", "-q", "--", relative],
                            cwd=root, env=git_env(), stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE, shell=False)
    if result.returncode not in (0, 1):
        raise Blocked("read-only ignore classification failed")
    return result.returncode == 0


def directory_names(root, relative):
    """Name-only inventory through anchored no-follow directory descriptors."""
    path = checked_path(root, relative)
    absolute = Path(os.path.abspath(path))
    flags = os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW
    fd = os.open(absolute.anchor, flags)
    try:
        for part in absolute.parts[1:]:
            next_fd = os.open(part, flags, dir_fd=fd)
            os.close(fd)
            fd = next_fd
        return frozenset(os.listdir(fd))
    finally:
        os.close(fd)


def duplicate_free(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise Blocked("duplicate catalog key")
        result[key] = value
    return result


def load_catalog(root):
    with input_stream(checked_path(root, CATALOG)) as stream:
        catalog = json.load(stream, object_pairs_hook=duplicate_free)
    validate_catalog(root, catalog)
    return catalog


def host_layer(path):
    match = re.fullmatch(r"tests/(unit|integration|extended)/test_[A-Za-z0-9_]+\.lua", path)
    return match[1] if match else None


def validate_catalog(root, catalog):
    if (not isinstance(catalog, dict) or
            set(catalog) != {"schema_version", "components", "extended_risks", "retirements"} or
            type(catalog["schema_version"]) is not int or catalog["schema_version"] != 2):
        raise Blocked("unsupported catalog schema")
    components = catalog["components"]
    if not isinstance(components, dict) or not components:
        raise Blocked("empty/invalid component map")
    valid_kinds = {"code", "fixture", "support", "runner", "host", "vendor", "static", "structure", "python_test", "packaging", "historical_snapshot"}
    owners, extended_only = set(), set()
    for name, component in components.items():
        if not re.fullmatch(r"[a-z][a-z0-9_.]*", name) or not isinstance(component, dict):
            raise Blocked("invalid component")
        if set(component) != {"paths", "dependencies", "kind"} or component["kind"] not in valid_kinds:
            raise Blocked("invalid component fields/kind: " + name)
        paths, dependencies = component["paths"], component["dependencies"]
        if not isinstance(paths, list) or not paths or not isinstance(dependencies, list):
            raise Blocked("invalid component paths/dependencies")
        if any(not isinstance(d, str) or d not in components for d in dependencies) or len(set(dependencies)) != len(dependencies):
            raise Blocked("unknown/duplicate component dependency")
        for path in paths:
            if not isinstance(path, str) or exclusion(path) or path in owners or any(c in path for c in "*?["):
                raise Blocked("excluded/duplicate/nonexact component path")
            checked_path(root, path)
            if (path in HISTORICAL_BLOCKERS) != (component["kind"] == "historical_snapshot"):
                raise Blocked("historical_snapshot kind reserved for exactly three known paths")
            if component["kind"] == "support":
                check_entry(path, component)
            owners.add(path)
        if any(host_layer(p) == "extended" for p in paths):
            if not all(host_layer(p) == "extended" for p in paths):
                raise Blocked("extended-only owner cannot mix normal/static paths: " + name)
            for path in paths:
                check_entry(path, component)
            extended_only.add(name)
    risks = catalog["extended_risks"]
    if not isinstance(risks, dict):
        raise Blocked("invalid extended risk map")
    for risk, entry in risks.items():
        if (not re.fullmatch(r"[a-z][a-z0-9_]*", risk) or not isinstance(entry, dict) or
                set(entry) != {"triggers", "suites", "reason"} or not isinstance(entry["reason"], str) or not entry["reason"]):
            raise Blocked("invalid extended risk")
        for key in ("triggers", "suites"):
            values = entry[key]
            if (not isinstance(values, list) or not values or
                    any(not isinstance(v, str) or v not in components for v in values) or len(set(values)) != len(values)):
                raise Blocked("invalid extended risk components")
        for owner in entry["suites"]:
            for path in components[owner]["paths"]:
                suite = check_entry(path, components[owner])
                if suite is None or "requested_argv" not in suite:
                    raise Blocked("risk suite must be runnable: " + owner)
    mapped = {owner for risk in risks.values() for owner in risk["suites"]}
    if extended_only - mapped:
        raise Blocked("extended-only owner requires risk membership: " + sorted(extended_only - mapped)[0])
    validate_retirements(root, catalog, owners)


def validate_retirements(root, catalog, owners):
    retirements, components = catalog["retirements"], catalog["components"]
    if not isinstance(retirements, dict):
        raise Blocked("invalid retirement map")
    for path, rule in retirements.items():
        if (not isinstance(path, str) or exclusion(path) or
                not re.fullmatch(r"tests/[A-Za-z0-9_]+\.lua", path) or
                path == "tests/run_profile.lua" or path in owners or path in HISTORICAL_BLOCKERS):
            raise Blocked("unsafe/colliding retired path")
        source = checked_path(root, path)
        try:
            source.lstat()
        except FileNotFoundError:
            pass
        else:
            raise Blocked("retired source still present: " + path)
        if not isinstance(rule, dict) or set(rule) != {"replacements", "evidence"}:
            raise Blocked("invalid retirement fields")
        replacements = rule["replacements"]
        if (not isinstance(replacements, list) or not replacements or
                any(not isinstance(r, str) or r not in components for r in replacements) or
                len(set(replacements)) != len(replacements)):
            raise Blocked("invalid retirement replacements")
        for replacement in replacements:
            component = components[replacement]
            if component["kind"] != "fixture" or any(
                    host_layer(p) is None
                    for p in component["paths"]):
                raise Blocked("retirement replacement must be runnable host owner")
            for p in component["paths"]:
                check_entry(p, component)
                with input_stream(checked_path(root, p)):
                    pass  # Existence/no-follow only; never execute or import a replacement here.
            # Inspect all reachable paths before classifying complete strongly connected
            # groups. A DFS back edge alone cannot identify every member of a cycle.
            seen, finished, reverse = set(), [], {}
            stack = [(replacement, False)]
            while stack:
                name, leaving = stack.pop()
                if leaving:
                    finished.append(name)
                    continue
                if name in seen:
                    continue
                seen.add(name)
                dependency = components[name]
                if any(p in HISTORICAL_BLOCKERS or p in retirements for p in dependency["paths"]):
                    raise Blocked("blocked/chained retirement replacement")
                if name in dependency["dependencies"]:
                    raise Blocked("cyclic retirement replacement dependency")
                reverse.setdefault(name, [])
                for target in dependency["dependencies"]:
                    reverse.setdefault(target, []).append(name)
                stack.append((name, True))
                stack.extend((d, False) for d in dependency["dependencies"])
            assigned = set()
            for name in reversed(finished):
                if name in assigned:
                    continue
                group, pending = [], [name]
                while pending:
                    member = pending.pop()
                    if member in assigned:
                        continue
                    assigned.add(member)
                    group.append(member)
                    pending.extend(reverse[member])
                if len(group) < 2:
                    continue
                if any(components[member]["kind"] != "code" for member in group):
                    raise Blocked("cyclic retirement replacement dependency")
                for member in group:
                    for p in components[member]["paths"]:
                        check_entry(p, components[member])
        if not any(host_layer(p) in ("unit", "integration")
                   for r in replacements for p in components[r]["paths"]):
            raise Blocked("retirement requires at least one normal host replacement")
        evidence = rule["evidence"]
        if not isinstance(evidence, str) or evidence.count("#") != 1:
            raise Blocked("invalid retirement evidence")
        document, anchor = evidence.split("#")
        if (exclusion(document) or not re.fullmatch(r"docs/[A-Za-z0-9_./-]+\.md", document) or
                not re.fullmatch(r"[a-z][a-z0-9-]*", anchor)):
            raise Blocked("unsafe retirement evidence")
        with input_stream(checked_path(root, document)) as stream:
            text = stream.read().decode("utf-8")
        explicit = re.search(r'<a\s+id=[\"\']' + re.escape(anchor) + r'[\"\']\s*></a>', text)
        headings = {re.sub(r"[^\w -]", "", h.lower()).replace(" ", "-")
                    for h in re.findall(r"^#{1,6} +(.+?)\s*#*\s*$", text, re.M)}
        if not explicit and anchor not in headings:
            raise Blocked("missing retirement evidence anchor")


def inventory(root):
    """Names/kinds only; prune private/ignored-output classes before any content read."""
    names = []
    for parent, directories, files in os.walk(root, followlinks=False):
        for leaf in sorted(directories + files):
            path = Path(parent) / leaf
            name = path.relative_to(root).as_posix()
            if exclusion(name) or leaf in (".cache", "__pycache__", ".opencode"):
                if leaf in directories:
                    directories.remove(leaf)
                continue
            checked_path(root, name)
            mode = path.lstat().st_mode
            if stat.S_ISREG(mode):
                names.append(name)
            elif not stat.S_ISDIR(mode):
                raise Blocked("unsupported discovery input: " + name)
    return sorted(names)


def nonruntime(name):
    if name == "AGENTS.md" or name.startswith(".opencode/"):
        return "instruction change: inspect applicable guidance; no addon-runtime tests selected solely for instructions"
    if name.startswith(".github/"):
        return None  # CI/release changes still need explicit classification.
    if name in ("PLAN.md", "TASKS.md", "README.md", "tools/README.md", ".luarc.json"):
        return "maintained document/editor metadata; no runtime coverage"
    if name.startswith("docs/") and name.endswith((".md", ".diff")):
        return "maintained documentation/evidence; links NOT certified"
    if name == "CraftArmy/Media/Icons/README.md":
        return "asset manifest; no runtime coverage"
    if name.startswith(("media/", "CraftArmy/Media/Icons/")) and name.endswith((".png", ".tga")):
        return "preserved asset; no runtime coverage"
    return None


def reverse_closure(components, seeds):
    selected = set(seeds)
    while True:
        added = {name for name, c in components.items() if selected.intersection(c["dependencies"])} - selected
        if not added:
            return selected
        selected.update(added)


def changed_paths(root, system):
    result = set()
    # Union transitions, not net HEAD->working bytes: an index change can be undone
    # in the working tree. Disable rename collapsing so source and destination survive.
    for args in (("diff", "--no-ext-diff", "--no-renames", "--name-only", "-z", "--cached", "HEAD", "--"),
                 ("diff", "--no-ext-diff", "--no-renames", "--name-only", "-z", "--"),
                 ("ls-files", "--others", "--exclude-standard", "-z")):
        data = system.git(root, *args)
        if data and not data.endswith(b"\0"):
            raise Blocked("malformed changed-path inventory")
        result.update(os.fsdecode(p) for p in data.split(b"\0") if p)
    return result


def check_entry(path, component):
    """Fixed command rules, never catalog-supplied argv or test imports."""
    kind = component["kind"]
    if path in HISTORICAL_BLOCKERS or kind == "historical_snapshot":
        if path not in HISTORICAL_BLOCKERS or kind != "historical_snapshot":
            raise Blocked("invalid historical path/kind")
        return dict(id="historical:" + path, path=path, layer="historical", kind="historical_snapshot",
                    execution_status="PROHIBITED", executed=False, reason=HISTORICAL_BLOCKERS[path],
                    current_replacements=HISTORICAL_REPLACEMENTS[path],
                    coverage_map="docs/references/test-categorisation.md#frozen-context-proofs-kept-historical",
                    context_limit="Preserved old source/context only; not executed or current regression PASS")
    if kind == "support":
        if not re.fullmatch(r"tests/fixtures/[A-Za-z0-9_]+\.lua", path):
            raise Blocked("support needs exact tests/fixtures Lua path")
        return None
    if host_layer(path):
        if kind != "fixture" or "validation.host" not in component["dependencies"]:
            raise Blocked("host test needs fixture ownership and explicit validation.host dependency")
        return {"id": "host:" + path, "path": path, "layer": path.split("/")[1],
                "requested_argv": ["lua5.1", "tests/run_profile.lua", path], "kind": "host"}
    if re.fullmatch(r"tests/[A-Za-z0-9_]+\.lua", path) and path != "tests/run_profile.lua" and kind == "fixture":
        return {"id": "legacy:" + path, "path": path, "layer": "integration",
                "requested_argv": ["lua5.1", path], "kind": "legacy_integration"}
    if re.fullmatch(r"tests/[A-Za-z0-9_]+\.py", path) and kind == "python_test":
        return {"id": "python:" + path, "path": path, "layer": "integration",
                "requested_argv": ["python3", "-B", path], "kind": "python_integration"}
    if re.fullmatch(r"tools/check_[a-z_]+\.py", path) and kind == "structure":
        return {"id": "structure:" + path, "path": path, "layer": "static",
                "requested_argv": ["python3", "-B", path], "kind": "structure"}
    if (path.endswith(".lua") and path.startswith(tuple(r + "/" for r in LUA_ROOTS[:3])) and kind == "code"):
        return None
    if path == "tests/run_profile.lua" and kind == "host":
        return None
    if path == "tests/vendor/luaunit/luaunit.lua" and kind == "vendor":
        return None
    if path in ("tools/run_validation.py", CATALOG) and kind == "runner":
        return None
    if kind in ("packaging", "static") and path.endswith((".toc", ".json", ".toml")):
        return None
    if kind == "static" and path in (".luacheckrc", ".styluaignore", ".gitignore"):
        return None
    if kind == "vendor" and path in (*VENDOR, "tests/vendor/luaunit/README.md"):
        return None
    raise Blocked("unknown executable/component classification: " + path)


def plan(root, profile="full", hints=(), *, _system=None, _names=None, _catalog=None):
    system = _system or System()
    try:
        catalog = load_catalog(root) if _catalog is None else _catalog
        if _catalog is not None:
            validate_catalog(root, catalog)
        components = catalog["components"]
        retirements = catalog["retirements"]
        names = inventory(root) if _names is None else sorted(_names)
        if len(set(names)) != len(names):
            raise Blocked("duplicate discovery input")
        owner = {path: name for name, c in components.items() for path in c["paths"]}
        # Duplicate fixtures supplied privately must still fail closed.
        if len(owner) != sum(len(c["paths"]) for c in components.values()):
            raise Blocked("duplicate ownership")
        changes = changed_paths(root, system) if profile == "affected" else set()
        changes.update(hints)
        seed_reasons, classifications, current_docs = {}, [], []
        for path in sorted(changes):
            if path.startswith(".github/"):
                raise Blocked("release input requires primary classification: " + path)
            if exclusion(path):
                raise Blocked("excluded changed hint/input; no content read")
            checked_path(root, path)
            if path in owner:
                seed_reasons[owner[path]] = seed_reasons.get(owner[path], []) + [path]
            elif path in retirements:
                for replacement in retirements[path]["replacements"]:
                    reason = path + " -> retirement:" + retirements[path]["evidence"]
                    seed_reasons[replacement] = seed_reasons.get(replacement, []) + [reason]
            elif path == "AGENTS.md" or path.startswith(".opencode/"):
                classifications.append({"path": path, "classification": nonruntime(path)})
            elif path in CURRENT_DOCUMENTS:
                current_docs.append(path)
                classifications.append({"path": path, "classification": "current document: bounded structural/inline-link checks only; no product-runtime evidence"})
            elif nonruntime(path):
                classifications.append({"path": path, "classification": nonruntime(path)})
            else:
                raise Blocked("unmapped changed path: " + path)
        entries, lua_paths = [], []
        for path in names:
            if exclusion(path):
                continue
            checked_path(root, path)
            if path not in owner:
                # Instructions are inspected by the agent, not addon-runtime test inputs.
                if path == "AGENTS.md" or nonruntime(path):
                    continue
                raise Blocked("unmapped discovery input: " + path)
            entry = check_entry(path, components[owner[path]])
            if path.endswith(".lua"):
                lua_paths.append(path)
            if entry:
                entry.update(component=owner[path], blocked_reason=HISTORICAL_BLOCKERS.get(path))
                entries.append(entry)
        present = set(names)
        # Missing mapped files, including deletions, cannot silently remove protection.
        missing = sorted(set(owner) - present)
        if missing:
            raise Blocked("missing mapped input: " + missing[0])
        affected_by = {seed: reverse_closure(components, {seed}) for seed in seed_reasons}
        affected = set().union(*affected_by.values()) if affected_by else set()
        risks = []
        for risk, rule in sorted(catalog["extended_risks"].items()):
            extended_suites = [c for c in rule["suites"]
                               if all(host_layer(p) == "extended" for p in components[c]["paths"])]
            impact = set(rule["triggers"]) | set(extended_suites)
            if profile in ("full", "extended") or affected.intersection(impact):
                reasons = [p + " -> " + seed + " -> risk:" + risk + " via:" + hit
                           for seed, closure in sorted(affected_by.items()) for hit in sorted(closure & impact)
                           for p in seed_reasons[seed]]
                risks.append({"id": risk, **rule,
                              "normal_suites": [c for c in rule["suites"] if c not in extended_suites],
                              "extended_only_suites": extended_suites,
                              "reasons": reasons or ["profile:" + profile + " complete risk inventory"],
                              "coverage": "normal overlap plus separately required extended-only workload" if extended_suites
                              else "overlapping normal commands; no extra case workload"})
        extended_owners = {c for rule in risks for c in rule["suites"]}
        mandatory_extended = {c for rule in risks for c in rule["extended_only_suites"]}
        selected, historical = [], []
        for entry in entries:
            if entry["kind"] == "historical_snapshot":
                impact = [p + " -> " + seed + " -> historical:" + entry["component"]
                          for seed, closure in sorted(affected_by.items()) if entry["component"] in closure
                          for p in seed_reasons[seed]]
                historical.append(dict(entry, affected=bool(impact), reasons=impact or ["visible historical context; execution prohibited"]))
                continue
            include = (profile == "full" and entry["layer"] != "extended" or
                       profile in ("unit", "integration") and entry["layer"] == profile or
                       profile == "extended" and entry["component"] in extended_owners or
                       profile == "affected" and (entry["component"] in affected or
                           entry["component"] in mandatory_extended or current_docs and entry["path"] == CURRENT_CHECK))
            if include:
                reasons = ["profile:" + profile]
                if profile == "affected":
                    reasons = [p + " -> " + seed + " -> dependent:" + entry["component"]
                               for seed, closure in sorted(affected_by.items()) if entry["component"] in closure
                                for p in seed_reasons[seed]]
                    if entry["path"] == CURRENT_CHECK:
                        reasons.extend(p + " -> current-document policy -> " + CURRENT_CHECK for p in current_docs)
                    if entry["layer"] == "extended":
                        reasons.extend(reason + " -> mandatory-extended:" + entry["component"]
                                       for rule in risks if entry["component"] in rule["extended_only_suites"]
                                       for reason in rule["reasons"])
                selected.append(dict(entry, reasons=reasons))
        if current_docs and not any(e["path"] == CURRENT_CHECK for e in entries):
            raise Blocked("current document requires mapped current structural checker")
        static_needed = profile == "full" or profile == "affected" and bool(affected or current_docs)
        if static_needed:
            def add(name, argv, reason):
                selected.append(dict(id=name, path=None, layer="static", kind="static", component="validation.static",
                                     requested_argv=argv, reasons=[reason], blocked_reason=None))
            add("foundation_integrity", ["python3", "-B", "-c", STATIC_CODE], "catalog/vendor/maintained Python integrity")
            if lua_paths and (profile == "full" or any(p.endswith(".lua") or p in (".luacheckrc", ".styluaignore", ".stylua.toml") for p in changes)):
                add("luacheck", ["luacheck", "--config", ".luacheckrc", *LUA_ROOTS], "maintained own Lua; vendor narrowly excluded")
                add("stylua", ["stylua", "--check", "--config-path", ".stylua.toml", *LUA_ROOTS], "maintained own Lua; vendor narrowly excluded")
                for path in lua_paths:
                    add("parse:" + path, ["luac5.1", "-p", path], "Lua5.1 syntax, including vendor")
            add("whitespace", ["git", "diff", "--no-ext-diff", "--check"], "working-tree whitespace; not a source freeze proof")
            selected[-1]["advisory"] = True
        selected.sort(key=lambda e: e["id"])
        reasons = [e["path"] + ": " + e["blocked_reason"] for e in selected if e["blocked_reason"]]
        readiness = "BLOCKED" if reasons else "READY" if selected else "EMPTY"
        catalog_hash = digest(encoded(catalog))
        normal = [e for e in entries if e["layer"] not in ("extended", "historical")]
        extended = [e for e in entries if e["layer"] == "extended"]
        manifest = tuple((e["id"], tuple(e["requested_argv"])) for e in selected)
        return dict(schema_version=4, status="PLAN_ONLY", profile=profile, execution_status=readiness,
                    catalog_sha256=catalog_hash, hints=sorted(set(hints)),
                    reasons=reasons, commands=selected, changes=sorted(changes), classifications=classifications,
                     required_extended=risks, discovered=len(entries), lua_paths=lua_paths,
                     retirements=[dict(path=p, **r) for p, r in sorted(retirements.items())],
                     historical_snapshots=sorted(historical, key=lambda e: e["path"]),
                      normal_discovered=len(normal), extended_only_discovered=len(extended),
                      historical_discovered=len(historical), normal_inventory=normal,
                      extended_only_inventory=extended, constraints=[],
                    extended_approval=extended_approval(root, profile, catalog_hash, manifest),
                    targets={"affected_units_seconds": 10, "all_units_seconds": 60, "full_seconds": 300},
                    target_evidence="UNMEASURED; targets are not cutoffs or permission to drop coverage")
    except (Blocked, OSError, ValueError, TypeError, KeyError) as error:
        reason = str(error) if isinstance(error, Blocked) else "catalog/discovery input unavailable or invalid"
        return dict(schema_version=4, status="PLAN_ONLY", profile=profile, execution_status="BLOCKED",
                     reasons=[reason], commands=[], changes=[], constraints=[], required_extended=[], historical_snapshots=[],
                     normal_inventory=[], extended_only_inventory=[], normal_discovered=0,
                     extended_only_discovered=0, historical_discovered=0, discovered=0,
                     extended_approval=extended_approval(root, profile, None, ()))


def validate_foundation(root):
    """Reusable offline integrity checks, not historical checkers or production execution."""
    catalog = load_catalog(root)
    for path, expected in VENDOR.items():
        if hash_file(checked_path(root, path)) != expected:
            raise Blocked("pinned vendor bytes changed: " + path)
    for path in inventory(root):
        if path.endswith(".py"):
            with input_stream(checked_path(root, path)) as stream:
                compile(stream.read(), path, "exec")  # No pycache or module execution.
    for folder in LUA_ROOTS[:3]:
        toc = checked_path(root, folder + "/" + folder + ".toc")
        with input_stream(toc) as stream:
            content = stream.read().lower().replace(b"\\", b"/")
            if b"tests/" in content or b"luaunit" in content:
                raise Blocked("development framework referenced by addon TOC")
    result = plan(root, _catalog=catalog)
    if not result.get("discovered"):
        raise Blocked("invalid/empty foundation inventory")
    print("PASS: catalog/discovery, pinned vendor integrity, in-memory Python syntax; no production tests executed")


def compare_protection(before, after, allowed):
    """Compare inspected snapshots as data; never rebaseline or read an artifact path here."""
    allowed = set(allowed)
    if before["head"] != after["head"] or before["index"] != after["index"]:
        raise Blocked("protected HEAD/index changed")
    if before["excluded"] != after["excluded"] or before["coverage"] != after["coverage"]:
        raise Blocked("snapshot coverage/exclusions changed")
    old = {f["path"]: f for f in before["files"]}
    new = {f["path"]: f for f in after["files"]}
    if len(old) != len(before["files"]) or len(new) != len(after["files"]):
        raise Blocked("duplicate snapshot identity")
    changed = sorted(p for p in set(old) | set(new) if old.get(p) != new.get(p))
    if set(changed) - allowed:
        raise Blocked("protected path changed: " + sorted(set(changed) - allowed)[0])
    return {"status": "PASS", "protected_files": len(set(old) - allowed),
            "changed": changed, "allowed": sorted(allowed), "head_index_preserved": True,
            "limits": "Git-visible sampled identities only; allowed-file semantics/history need separate review"}


def snapshot(root, system):
    """Ephemeral drift guard only; never persist this inventory or source contents."""
    inventory = system.git(root, "ls-files", "-z", "--cached", "--others", "--exclude-standard")
    if inventory and not inventory.endswith(b"\0"):
        raise Blocked("malformed Git inventory")
    names = sorted(set(os.fsdecode(p) for p in inventory.split(b"\0") if p))
    included, excluded = [], []
    for name in names:
        reason = exclusion(name)
        if reason:
            excluded.append({"path": name, "reason": reason})
            continue  # Never stat/open excluded inputs, including excluded symlinks.
        path = checked_path(root, name)
        try:
            mode = path.lstat().st_mode
        except FileNotFoundError:
            included.append({"path": name, "state": "MISSING", "sha256": None})
            continue
        if not stat.S_ISREG(mode):
            raise Blocked("unsupported included input kind")
        included.append({"path": name, "state": "REGULAR", "sha256": hash_file(path)})
    index_name = os.fsdecode(system.git(root, "rev-parse", "--git-path", "index")).rstrip("\n")
    index = Path(os.path.abspath(root / index_name))
    # Linked-worktree indexes may be outside root; metadata only, never follow symlinks.
    checked_path(Path(index.anchor), str(index.relative_to(index.anchor)))
    try:
        index_hash = hash_file(index)
        index_state = "REGULAR"
    except FileNotFoundError:
        index_hash, index_state = None, "MISSING"
    return {"schema_version": 1, "coverage": COVERAGE, "files": included,
            "excluded": excluded, "head": os.fsdecode(system.git(root, "rev-parse", "HEAD")).rstrip("\n"),
            "porcelain_status": os.fsdecode(system.git(root, "status", "--porcelain=v1", "-z", "--untracked-files=all")),
            "index": {"path": str(index), "state": index_state, "sha256": index_hash}}


class System:
    """Private injectable dependencies; the CLI never accepts fixture commands or roots."""
    def which(self, name):
        found = shutil.which(name)
        return os.path.abspath(found) if found else None

    def git(self, root, *args):
        executable = self.which("git")
        if not executable:
            raise Blocked("missing executable: git")
        result = subprocess.run([executable, *args], cwd=root, env=git_env(),
                                stdout=subprocess.PIPE, stderr=subprocess.PIPE, shell=False)
        if result.returncode:
            raise Blocked("read-only Git metadata command failed")
        return result.stdout

    def confirm_root(self, root):
        found = os.fsdecode(self.git(root, "rev-parse", "--show-toplevel")).rstrip("\n")
        if Path(found).resolve() != root:
            raise Blocked("Git root mismatch")

    def ignored(self, root, relative):
        self.git(root, "check-ignore", "-q", "--", relative)

    def snapshot(self, root):
        return snapshot(root, self)

    def write_report(self, directory, value):
        atomic_report(directory, value)

    def open_log(self, path):
        return path.open("xb", buffering=0)

    def popen(self, argv, **kwargs):
        return subprocess.Popen(argv, **kwargs)

    def run_id(self):
        return datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ-") + uuid.uuid4().hex


def git_env():
    return dict(os.environ, GIT_OPTIONAL_LOCKS="0")


def atomic_report(directory, value):
    temporary = directory / (".results-" + uuid.uuid4().hex + ".tmp")
    try:
        with temporary.open("xb") as stream:
            stream.write(encoded(value))
            stream.flush()
            os.fsync(stream.fileno())
        os.replace(temporary, directory / "results.json")
    finally:
        temporary.unlink(missing_ok=True)


def log_names(command_id):
    if not isinstance(command_id, str):
        raise Blocked("invalid prior command identifier")
    log_id = command_id
    if not re.fullmatch(r"[A-Za-z0-9_-]+", log_id):
        log_id = re.sub(r"[^A-Za-z0-9_-]", "_", log_id) + "-" + digest(log_id.encode())[:12]
    return log_id + ".stdout.log", log_id + ".stderr.log"


def previous_outputs(root, directory):
    """Only logs explicitly recorded by this runner may be replaced."""
    summary = checked_path(root, (directory / "results.json").relative_to(root).as_posix())
    if not summary.exists():
        return []
    with input_stream(summary) as stream:
        report = json.load(stream, object_pairs_hook=duplicate_free)
    if (not isinstance(report, dict) or report.get("schema_version") != 2 or
            report.get("root") != str(root) or not isinstance(report.get("runner"), dict) or
            report["runner"].get("path") != "tools/run_validation.py" or
            not isinstance(report.get("commands"), list)):
        raise Blocked("unrecognized previous validation summary; preserve existing output")
    owned = set()
    for command in report["commands"]:
        if not isinstance(command, dict):
            raise Blocked("invalid previous command record")
        for key, expected in zip(("stdout", "stderr"), log_names(command.get("id"))):
            name = command.get(key)
            if name is None:
                continue
            if name != expected:
                raise Blocked("invalid previous log reference")
            path = checked_path(root, (directory / name).relative_to(root).as_posix())
            if path.exists():
                if not stat.S_ISREG(path.lstat().st_mode):
                    raise Blocked("unsafe previous validation output")
                owned.add(path)
    # Validate all referenced outputs before removing any; preserve unrecorded files.
    return [*sorted(owned), summary]


def new_directory(root, system, profile="fixture"):
    """Own one bounded latest-output directory; never prune historical artifacts."""
    if profile not in (*PROFILES, "fixture"):
        raise Blocked("invalid output profile")
    run_id = system.run_id()
    if not re.fullmatch(r"[A-Za-z0-9_-]+", run_id):
        raise Blocked("invalid run identifier")
    relative = "artifacts/validation/latest-" + profile
    target = checked_path(root, relative)
    system.ignored(root, relative + "/")
    for parent in (root / "artifacts", root / "artifacts/validation", target):
        try:
            parent.mkdir(mode=0o700)
        except FileExistsError:
            if parent.is_symlink() or not parent.is_dir():
                raise Blocked("unsafe output ancestor")
    lock = checked_path(root, relative + "/.running.lock")
    with lock.open("xb") as stream:
        system.output_lock = lock
        stream.write(run_id.encode())
    for path in previous_outputs(root, target):
        path.unlink()
    return run_id, target


def stop_child(child):
    """Reap even on repeated interrupts; POSIX session includes descendant processes."""
    def send(sig, force=False):
        try:
            if os.name == "posix":
                os.killpg(child.pid, sig)
            elif force:
                child.kill()
            else:
                child.terminate()
        except ProcessLookupError:
            pass
    send(signal.SIGTERM)
    deadline = time.monotonic() + 2.0
    while True:
        try:
            child.wait(timeout=max(0.01, deadline - time.monotonic()))
            break
        except KeyboardInterrupt:
            continue
        except subprocess.TimeoutExpired:
            break
    # Kill the group even when the leader exited but a descendant ignored TERM.
    send(getattr(signal, "SIGKILL", signal.SIGTERM), force=True)
    while True:
        try:
            child.wait()
            return
        except KeyboardInterrupt:
            continue


def historical_command(root, argv):
    """Intrinsic known-path guard, including lexical ./, parent and absolute aliases.

    No following symlinks, source reads or arbitrary-code interpretation. Private injected
    manifests are test plumbing, not a sandbox for malicious executable code.
    """
    for argument in argv:
        if not isinstance(argument, str):
            continue
        path = os.path.abspath(root / argument)
        if any(path == os.path.abspath(root / known) for known in HISTORICAL_BLOCKERS):
            return True
    return False


def extended_command(root, argv):
    """Lexical host-path guard, independent of claimed layer/ID or ./, ../, absolute aliases.

    No source/old-artifact reads or symlink traversal. Like the historical guard, this
    detects path arguments, not arbitrary code hidden in -c strings or a malicious wrapper.
    """
    # Full/affected syntax validation MUST retain extended files without executing them.
    # This is only the exact maintained parse argv, not a claimed layer/command ID.
    if len(argv) == 3 and os.path.basename(argv[0]) == "luac5.1" and argv[1] == "-p":
        return False
    return any(isinstance(arg, str) and host_layer(
        os.path.relpath(os.path.abspath(root / arg), root)) == "extended" for arg in argv)


def extended_approval(root, profile, catalog_hash, manifest):
    extended = [name for name, argv in manifest if extended_command(root, argv)]
    required = profile == "extended" or bool(extended)
    scope = {"profile": profile, "catalog_sha256": catalog_hash, "commands": commands(manifest)}
    reasons = (["profile:extended always requires approval, including normal overlap"] if profile == "extended" else [])
    reasons.extend("extended-only execution: " + name for name in extended)
    return {"required": required, "token": digest(encoded(scope)) if required else None,
            "scope": scope, "reasons": reasons,
            "estimate": "UNKNOWN; no historical artifacts or timings are discovered by this runner",
            "warning": "WARNING: Obtain a NEW affirmative user decision before EVERY real extended batch. "
            "Show exact scope/reasons and comparable attributed duration or uncertainty first. "
            "Deferral leaves extended checks NOT RUN and acceptance pending. "
            "The deterministic token is DECLARED scope confirmation, not authenticated or reusable permission."
            if required else "No extended execution selected; normal PASS does not certify outstanding extended obligations."}


def execute(root, actor, *, _manifest=None, _system=None, _plan=None, _gate_started=None, approve_extended=None):
    system = _system or System()
    previous_lock = getattr(system, "output_lock", None)
    try:
        return _execute(root, actor, _manifest=_manifest, _system=system, _plan=_plan,
                        _gate_started=_gate_started, approve_extended=approve_extended)
    finally:
        lock = getattr(system, "output_lock", None)
        if lock is not None and lock != previous_lock:
            system.output_lock = previous_lock
            lock.unlink()


def _execute(root, actor, *, _manifest=None, _system=None, _plan=None, _gate_started=None, approve_extended=None):
    """Private fixture injection is intentionally absent from the public CLI."""
    gate_started = time.monotonic() if _gate_started is None else _gate_started
    system = _system or System()
    if _plan is not None:
        if _plan.get("execution_status") != "READY" or not _plan.get("commands"):
            print(json.dumps({"status": "BLOCKED", "reason": "selected plan is blocked or empty",
                              "plan": _plan, "actor": actor, "attribution": "DECLARED_ONLY"}))
            return 2
        if any(e.get("kind") == "historical_snapshot" for e in _plan["commands"]):
            print("BLOCKED: historical snapshots cannot be execution commands", file=sys.stderr)
            return 2
        _manifest = tuple((e["id"], tuple(e["requested_argv"])) for e in _plan["commands"])
    if not _manifest:
        print("BLOCKED: no explicit selected execution plan", file=sys.stderr)
        return 2
    if any(historical_command(root, argv) for _, argv in _manifest):
        print("BLOCKED: historical checks cannot execute; no child launched", file=sys.stderr)
        return 2
    approval = extended_approval(root, (_plan or {}).get("profile"),
                                 (_plan or {}).get("catalog_sha256"), _manifest)
    claimed_extended = any(e.get("layer") == "extended" for e in (_plan or {}).get("commands", []))
    if approval["required"] or claimed_extended or approve_extended is not None:
        print(approval["warning"], file=sys.stderr)
        # Do not trust an injected layer/approval dictionary or accept an unscoped private
        # manifest. Recompute the scope from the entire actual selected argv before ANY
        # root/tool/output/snapshot work. Resampled plan/input checks still precede children.
        valid_scope = (_plan is not None and _plan.get("profile") in PROFILES and
                       isinstance(_plan.get("catalog_sha256"), str) and
                       re.fullmatch(r"[0-9a-f]{64}", _plan["catalog_sha256"]) and
                       _plan.get("extended_approval") == approval)
        if (not approval["required"] or not valid_scope or not isinstance(approve_extended, str) or
                not re.fullmatch(r"[0-9a-f]{64}", approve_extended) or approve_extended != approval["token"]):
            print("BLOCKED: matching declared extended approval for this inspected batch is required; "
                  "invalid/unneeded token or unscoped manifest; no child/output created", file=sys.stderr)
            return 2
        # A formerly matching token/plan can already be stale against current inputs.
        # Reject it before output creation too; retain the later snapshot/resampling guard
        # for drift during ordinary execution preflight.
        if plan(root, _plan["profile"], _plan.get("hints", ()), _system=system) != _plan:
            print("BLOCKED: extended approval selection/catalog is stale; no child/output created", file=sys.stderr)
            return 2
    approval = dict(approval, supplied_token=approve_extended,
                    attribution="DECLARED_ONLY; not authenticated human approval, review or acceptance")
    report, directory, entry, child = None, None, None, None
    before, after = None, None
    status, reasons = "BLOCKED", []
    report_failed = False

    def persist():
        nonlocal report_failed
        try:
            system.write_report(directory, report)
        except (OSError, Blocked, ValueError, KeyboardInterrupt):
            report_failed = True
            raise

    try:
        system.confirm_root(root)
        run_id, directory = new_directory(root, system, (_plan or {}).get("profile", "fixture"))
        entries = []
        for item in commands(_manifest):
            entries.append(dict(item, actual_argv=None, resolved_executable=None,
                                cwd=str(root), status="NOT_RUN", reason="pending",
                                started_at=None, ended_at=None, duration_seconds=None,
                                exit_code=None, stdout=None, stderr=None))
        report = dict(schema_version=2, run_id=run_id, root=str(root), actor=actor,
                      attribution="DECLARED_ONLY; not authenticated or independent evidence",
                      started_at=utc(), ended_at=None, status="RUNNING", reasons=[],
                      manifest=identity(_manifest), runner={"path": "tools/run_validation.py",
                      "sha256": hash_file(checked_path(root, "tools/run_validation.py"))},
                       coverage=COVERAGE, exclusions="Private/output classes excluded before content reads",
                       retention="Latest attempt per profile; supersedes prior results/logs; no saved input inventories",
                       input_stable=None, commands=entries, extended_approval=approval)
        if _plan is not None:
            report["selection"] = _plan
            for item, planned in zip(entries, _plan["commands"]):
                item["selection_reasons"] = planned["reasons"]
                item["advisory"] = planned.get("advisory", False)
        persist()
        for item in entries:
            tool = system.which(item["requested_argv"][0])
            if not tool:
                raise Blocked("missing executable: " + item["requested_argv"][0])
            item["resolved_executable"] = str(Path(tool).absolute())
            item["actual_argv"] = [item["resolved_executable"], *item["requested_argv"][1:]]
        before = system.snapshot(root)
        report["scope"] = {"head": before["head"], "changed_paths": (_plan or {}).get("changes", []),
                           "limits": "Working tree may be dirty; input drift guard is memory-only, not a source archive"}
        persist()
        if _plan is not None:
            current_plan = plan(root, _plan["profile"], _plan.get("hints", ()), _system=system)
            if current_plan != _plan or system.snapshot(root) != before:
                raise Blocked("selection/input changed before launch; no child started")
        status = "PASS"
        for number, entry in enumerate(entries, 1):
            start = None
            launched = False
            try:
                out_name, err_name = log_names(entry["id"])
                with system.open_log(directory / out_name) as out:
                    with system.open_log(directory / err_name) as err:
                        entry.update(status="RUNNING", reason=None, started_at=utc(),
                                     stdout=out_name, stderr=err_name)
                        persist()
                        print(f"CHECK {number}/{len(entries)} START {entry['id']}", flush=True)
                        start = time.monotonic()  # Child spawn/wait, not log/snapshot/report preparation.
                        child = system.popen(entry["actual_argv"], cwd=root, shell=False,
                                             env=git_env(), stdout=out, stderr=err,
                                             start_new_session=(os.name == "posix"))
                        launched = True
                        code = child.wait()
                        child = None
                        entry.update(exit_code=code, status="PASS" if code == 0 else
                                     "WARN" if entry.get("advisory") else "FAIL")
            except KeyboardInterrupt:
                if child is not None:
                    stop_child(child)
                    entry["exit_code"] = child.returncode
                    child = None
                entry.update(status="INTERRUPTED", reason="graceful interrupt")
                raise
            except (OSError, Blocked):
                if child is not None:
                    stop_child(child)
                    entry["exit_code"] = child.returncode
                    child = None
                entry.update(status="BLOCKED", reason="command launch/log/report error")
                raise
            finally:
                if launched:
                    entry.update(ended_at=utc(), duration_seconds=time.monotonic() - start)
                else:
                    entry.update(started_at=None, ended_at=None, duration_seconds=None,
                                 stdout=None, stderr=None)
            if entry["exit_code"] != 0 and entry.get("advisory"):
                reasons.append("advisory check failed: " + entry["id"])
            elif entry["exit_code"] != 0:
                status = "FAIL"
                reasons.append("child failed: " + entry["id"])
            persist()
            print(f"CHECK {number}/{len(entries)} {entry['status']} {entry['id']} "
                  f"{entry['duration_seconds']:.3f}s", flush=True)
            after = system.snapshot(root)
            if after != before:
                status = "DRIFT"
                reasons.append("input or Git metadata drift after: " + entry["id"])
            if status != "PASS":
                break
        if status == "PASS":
            after = system.snapshot(root)
            if after != before:
                status = "DRIFT"
                reasons.append("final input or Git metadata drift")
    except KeyboardInterrupt:
        status = "INTERRUPTED"
        reasons.append("graceful interrupt; remaining commands not run")
    except Blocked as error:
        status = "BLOCKED"
        reasons.append(str(error))
    except (OSError, ValueError):
        status = "BLOCKED"
        # No raw OS/Git/child exception text: it can contain sensitive output or names.
        reasons.append("bookkeeping/output/preflight error; no retry performed")
    if report_failed:
        print("BLOCKED: report could not be safely persisted; no retry or PASS claim; " +
              "; ".join(reasons), file=sys.stderr)
        return 2
    if report is not None:
        for item in report["commands"]:
            if item["status"] == "NOT_RUN":
                item["reason"] = "not started: " + status
        report.update(status="FINALIZING", reasons=reasons, ended_at=utc())
        timed = [e for e in entries if e["duration_seconds"] is not None]
        report["slow_checks"] = [{"id": e["id"], "duration_seconds": e["duration_seconds"]}
                                 for e in sorted(timed, key=lambda e: (-e["duration_seconds"], e["id"]))[:10]]
        total = sum(e["duration_seconds"] for e in timed)
        unit_ids = {e["id"] for e in (_plan or {}).get("commands", []) if e["layer"] == "unit"}
        unit_seconds = sum(e["duration_seconds"] for e in timed if e["id"] in unit_ids)
        target = {"full": 300, "unit": 60}.get((_plan or {}).get("profile"))
        report["timing"] = {"child_seconds": total, "target_seconds": target,
                             "gate_seconds": None, "bookkeeping_seconds": None,
                             "target_overrun": None,
                             "target_basis": "gate_seconds" if (_plan or {}).get("profile") == "full" else "unit_seconds",
                             "unit_seconds": unit_seconds,
                            "affected_units_overrun": unit_seconds > 10 if (_plan or {}).get("profile") == "affected" else None,
                            "limits": "Targets only; no timeout or coverage reduction. Local host evidence, not client timing."}
        try:
            report["input_stable"] = after == before if after is not None and before is not None else None
            # Publish completion bookkeeping before sampling gate wall time. FINALIZING is not PASS.
            system.write_report(directory, report)
            gate_seconds = time.monotonic() - gate_started
            report["timing"].update(
                gate_seconds=gate_seconds, bookkeeping_seconds=max(0.0, gate_seconds - total),
                gate_boundary="CLI entry (or private execute entry) through memory-only drift checks/completion bookkeeping; excludes only publication of these timing fields and terminal summary",
                target_overrun=(gate_seconds if (_plan or {}).get("profile") == "full" else unit_seconds) > target
                if target is not None else None)
            report.update(status=status, ended_at=utc())
            system.write_report(directory, report)
        except (OSError, Blocked, ValueError, KeyboardInterrupt):
            print("BLOCKED: final report could not be safely persisted; no PASS claim; " +
                  "; ".join(reasons), file=sys.stderr)
            return 2
        print("SLOW CHECKS: " + "; ".join(f"{e['id']}={e['duration_seconds']:.3f}s" for e in report["slow_checks"]))
        if report["timing"]["target_overrun"] or report["timing"]["affected_units_overrun"]:
            print("TARGET OVERRUN: measured host duration exceeds target; no checks dropped or limits changed")
        print(json.dumps({"status": status, "report": str(directory / "results.json"),
                          "actor": actor, "attribution": "DECLARED_ONLY"}))
    else:
        print("BLOCKED: safe run report unavailable; no evidence persistence claimed; " +
              "; ".join(reasons), file=sys.stderr)
    return CODES[status]


def main(argv=None):
    gate_started = time.monotonic()
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    parser.add_argument("--execute", action="store_true", help="requires approval of the entire displayed selected plan")
    parser.add_argument("--actor", choices=ACTORS, help="declared label, not authenticated identity")
    parser.add_argument("--profile", choices=PROFILES, help="default full plan; execution requires explicit profile")
    parser.add_argument("--changed", action="append", default=[], metavar="PATH", help="additive affected-path hint; never excludes real changes")
    parser.add_argument("--approve-extended", metavar="TOKEN",
                        help="declared exact batch token, ONLY after a NEW affirmative user decision for this real extended batch")
    args = parser.parse_args(argv)
    if args.execute != bool(args.actor):
        parser.error("--execute and --actor must be supplied together")
    if args.execute and not args.profile:
        parser.error("execution requires an explicit --profile")
    if args.approve_extended is not None and not args.execute:
        parser.error("--approve-extended requires explicit --profile, --execute and --actor")
    root = Path(__file__).resolve().parent.parent
    selected = plan(root, args.profile or "full", args.changed)
    # Display the exact selection/reasons before execute can perform preflight or start a child.
    print(json.dumps(selected, indent=2), flush=True)
    if not args.execute:
        return 0
    if selected["execution_status"] == "EMPTY":
        print("NO CHECKS: changed inputs select no runtime validation; inspect instruction/document notices.")
        return 0
    return execute(root, args.actor, _plan=selected, _gate_started=gate_started, approve_extended=args.approve_extended)


if __name__ == "__main__":
    sys.exit(main())
