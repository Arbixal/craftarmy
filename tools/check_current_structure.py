#!/usr/bin/env python3
"""Opt-in current source/docs checks. Not Lua, client, archive or runtime evidence.

No historical checker imports/execution, hash normalization, recursive document scan,
network, arbitrary CLI root or output overrides. See the approved C01-C13 coverage map.
"""
import importlib.util
from pathlib import Path, PurePosixPath
import re
import stat
import sys
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parent.parent
_spec = importlib.util.spec_from_file_location("current_structure_policy", ROOT / "tools/run_validation.py")
POLICY = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(POLICY)

# Independent accepted contracts, never inferred from candidate input.
DASHBOARD = tuple(n + ".lua" for n in (
    "Core", "Storage", "Data", "Knowledge", "Collectors", "KnowledgeCheck", "Details",
    "ViewModel", "Dashboard", "SelfTests", "Commands",
))
DIAGNOSTICS = ("Core.lua", "Probes.lua", "SelfTests.lua", "Commands.lua")
PROBE = ("Core.lua", "Capture.lua", "SelfTests.lua", "Commands.lua")
PROBE_METADATA = {
    "Interface": "120107", "Title": "CraftArmy Guide Probe (Development Only)",
    "Version": "0.1.2-dev",
    "Notes": "Development-only manual read-only, session-only probe; excluded from production release archives.",
    "X-CraftArmy-DevelopmentOnly": "1",
}
TOCS = {
    "CraftArmy": (DASHBOARD, "0.2.0-mvp"),
    "CraftArmy_Diagnostics": (DIAGNOSTICS, "0.1.1-diagnostic"),
    "CraftArmy_GuideProbe": (PROBE, "0.1.2-dev"),
}
PROBE_DOC = "docs/guides/guide-probe-validation.md"
PROBE_SOURCES = tuple("CraftArmy_GuideProbe/" + n for n in PROBE)
HYGIENE = (*PROBE_SOURCES, "CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc",
           "tests/guide_probe.lua", PROBE_DOC, "TASKS.md")
REQUIRED = frozenset((
    *("CraftArmy/" + n for n in DASHBOARD), "CraftArmy/CraftArmy.toc",
    "tests/dashboard.lua", "tools/check_dashboard.py", "docs/dashboard/README.md",
    "docs/dashboard/schema.md", "docs/dashboard/evidence.md",
    *PROBE_SOURCES, "CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc",
    "tests/guide_probe.lua", "tools/check_guide_probe.py", PROBE_DOC,
    "tests/interface_metadata.py", "docs/compatibility/interface-120107.md", "TASKS.md",
    "tools/check_current_structure.py", "tests/test_current_structure.py",
))
WARNINGS = ("DEVELOPMENT ONLY", "excluded from production release archives", "No release archive",
            "UNVERIFIED", "installation", "native")
PRIVATE_REFERENCE = re.compile(
    r"/(?:home|Users)/[A-Za-z0-9_]|[A-Z]:\\[A-Za-z0-9_]|(?:WTF/Account|SavedVariables)/[A-Za-z0-9_]"
)
PLACEHOLDER = re.compile(r"@[^@\n]+@|\b(?:TODO|TBD|PLACEHOLDER)\b|<[^>]+>", re.I)


def _prose(text):
    """Inline Markdown subset: ignore fenced examples and inline code, never execute it."""
    lines, fence = [], None
    for line in text.splitlines():
        marker = re.match(r"^\s{0,3}(`{3,}|~{3,})", line)
        if marker:
            run = marker[1]
            if fence is None:
                fence = run
            elif run[0] == fence[0] and len(run) >= len(fence):
                fence = None
            lines.append("")
        elif fence is None:
            lines.append(line)
        else:
            lines.append("")
    return "\n".join(lines)


def anchors(text):
    result, counts = set(), {}
    for heading in re.findall(r"^#{1,6}\s+(.+?)\s*#*\s*$", _prose(text), re.M):
        heading = re.sub(r"[\[\]`*_]", "", heading).lower()
        slug = re.sub(r"[^\w\-\s]", "", heading, flags=re.UNICODE).replace(" ", "-")
        n = counts.get(slug, 0)
        counts[slug] = n + 1
        result.add(slug if n == 0 else f"{slug}-{n}")
    result.update(re.findall(r'<a\s+(?:name|id)=[\"\']([^\"\']+)', _prose(text)))
    return result


def _links(text):
    text = re.sub(r"(`+).*?\1", "", _prose(text))
    return re.findall(r"\[[^\]]*\]\(([^\s)]+)(?:\s+[^)]*)?\)", text)


class _Check:
    def __init__(self, root, visible, ignored):
        self.root, self.visible, self.ignored = root, visible, ignored
        self.findings, self.unverified, self.cache = [], [], {}
        self.links, self.documents = 0, 0

    def fail(self, code, name, message):
        advisory = (code == "C12" or code == "C07" and name.endswith(".md") or
                    code == "C01" and name.endswith(".md") and name != PROBE_DOC)
        entry = {"code": code, "path": name, "message": message,
                 "severity": "warning" if advisory else "error"}
        if entry not in self.findings:
            self.findings.append(entry)

    def notice(self, name, reason, target=None):
        self.unverified.append({"source": name, "reason": reason,
                                **({"target": target} if target else {})})

    def regular(self, name, code):
        try:
            if POLICY.exclusion(name) or name not in self.visible:
                raise POLICY.Blocked("required input excluded or not Git-visible")
            path = POLICY.checked_path(self.root, name)
            if not stat.S_ISREG(path.lstat().st_mode):
                raise POLICY.Blocked("required input is not a regular file")
            return path
        except (OSError, ValueError, POLICY.Blocked) as exc:
            # Do not disclose raw OS errors/absolute/private paths.
            reason = str(exc) if isinstance(exc, POLICY.Blocked) else type(exc).__name__
            self.fail(code, name, "unsafe/missing input: " + reason)
            return None

    def text(self, name, code):
        if name in self.cache:
            return self.cache[name]
        path = self.regular(name, code)
        value = None
        if path is not None:
            try:
                with POLICY.input_stream(path) as stream:
                    value = stream.read().decode("utf-8")
            except (OSError, UnicodeError, POLICY.Blocked) as exc:
                self.fail(code, name, "unreadable/invalid text: " + type(exc).__name__)
        self.cache[name] = value
        return value

    def toc(self, folder, order, version):
        name = folder + "/" + folder + ".toc"
        text = self.text(name, "C02")
        if text is None:
            return
        if not text.startswith("## Interface: 120107\n") or text.count("## Interface:") != 1:
            self.fail("C02", name, "expected one first exact Interface: 120107 header")
        if not text.endswith("\n") or "\r" in text or "\0" in text:
            self.fail("C02", name, "invalid TOC newline/content")
        metadata, entries = {}, []
        for raw in text.splitlines():
            line = raw.strip()
            if line.startswith("##"):
                key, sep, value = line[2:].partition(":")
                key, value = key.strip(), value.strip()
                if not sep or not key or key in metadata:
                    self.fail("C03", name, "malformed/duplicate metadata")
                metadata[key] = value
            elif line and (folder == "CraftArmy_GuideProbe" or not line.startswith("#")):
                entries.append(line)
                self.regular(folder + "/" + line, "C04")
        if entries != list(order):
            self.fail("C04", name, "entries must match exact ordered manifest, without duplicates")
        if metadata.get("Version") != version:
            self.fail("C03", name, "unexpected current Version")
        if folder == "CraftArmy_GuideProbe":
            if metadata != PROBE_METADATA:
                self.fail("C03", name, "expected exact development-only metadata; no extra directives")
        elif folder == "CraftArmy":
            if not metadata.get("Title"):
                self.fail("C03", name, "missing/empty Title")
            if metadata.get("SavedVariables") != "CraftArmyDB":
                self.fail("C05", name, "SavedVariables must be exactly CraftArmyDB")
            if any("SavedVariables" in k and k != "SavedVariables" for k in metadata):
                self.fail("C05", name, "additional SavedVariables declaration")
            if any(k in metadata for k in ("Dependencies", "RequiredDeps", "OptionalDeps", "LoadWith")):
                self.fail("C05", name, "addon dependency/loading directive")
            if PLACEHOLDER.search(text):
                self.fail("C05", name, "unfilled metadata placeholder")
        # Diagnostics' remaining metadata, DB naming and required-file predicates are
        # provided by unchanged check_diagnostics.py, not imported/executed here.

    def link(self, source, target):
        self.links += 1
        name = None
        try:
            parts = urlsplit(target)
            if parts.scheme or parts.netloc:
                self.notice(source, "external URL not fetched")
                return
            decoded = unquote(parts.path)
            if "\0" in decoded or "\\" in decoded or decoded.startswith("/"):
                raise POLICY.Blocked("unsafe local link spelling")
            # Relative ../ links within the repository are normal documentation links.
            components = list(PurePosixPath(source).parent.parts) if decoded else []
            walked = ["/".join(components)] if components else []
            for part in decoded.split("/") if decoded else ():
                if part == "..":
                    if not components:
                        raise POLICY.Blocked("local link escapes repository")
                    components.pop()
                elif part not in ("", "."):
                    components.append(part)
                    walked.append("/".join(components))
            name = "/".join(components) if decoded else source
            if not name:
                # A contained lexical destination can be the known repository directory,
                # not a missing Git-relative file. Keep empty paths out of shared helpers.
                # Check traversed directories too: alias/.. must not erase a symlink,
                # missing directory or non-directory from the no-follow route checks.
                for relative in walked:
                    if POLICY.exclusion(relative):
                        self.notice(source, "excluded/private evidence route not inspected")
                        return
                    if relative not in self.visible and not any(p.startswith(relative + "/") for p in self.visible):
                        if self.ignored(relative):
                            self.notice(source, "ignored evidence route not inspected")
                            return
                        raise POLICY.Blocked("root link route missing or not Git-visible")
                    route = POLICY.checked_path(self.root, relative)
                    if not stat.S_ISDIR(route.lstat().st_mode):
                        raise POLICY.Blocked("root link route is not a directory")
                root = self.root.absolute()
                directory = POLICY.checked_path(Path(root.anchor), root.relative_to(root.anchor).as_posix())
                if not stat.S_ISDIR(directory.lstat().st_mode):
                    raise POLICY.Blocked("repository root is not a directory")
                if parts.fragment:
                    self.notice(source, "non-Markdown fragment unverified; target content not inspected", ".")
                return
            if POLICY.exclusion(name):
                self.notice(source, "excluded/private evidence target not inspected")
                return
            if name not in self.visible and name not in POLICY.CURRENT_DOCUMENTS:
                directory = any(p.startswith(name.rstrip("/") + "/") for p in self.visible)
                if not directory:
                    if self.ignored(name):
                        self.notice(source, "ignored evidence target not inspected")
                        return
                    raise POLICY.Blocked("target missing or not Git-visible; not an ignored input")
            path = POLICY.checked_path(self.root, name)
            mode = path.lstat().st_mode
            if not (stat.S_ISREG(mode) or stat.S_ISDIR(mode)):
                raise POLICY.Blocked("unsupported link target kind")
            if name.endswith(".md") and name not in POLICY.CURRENT_DOCUMENTS:
                self.notice(source, "outside maintained Markdown content allowlist (historical/evidence or unscoped); content/anchor unverified", name)
                return
            if parts.fragment:
                if name.endswith(".md") and stat.S_ISREG(mode):
                    text = self.text(name, "C12")
                    if text is not None and unquote(parts.fragment) not in anchors(text):
                        self.fail("C12", source, "missing local anchor: " + name + "#" + unquote(parts.fragment))
                else:
                    self.notice(source, "non-Markdown fragment unverified; target content not inspected", name)
        except (OSError, ValueError, POLICY.Blocked) as exc:
            reason = str(exc) if isinstance(exc, POLICY.Blocked) else type(exc).__name__
            detail = " (" + name + ")" if name and not POLICY.exclusion(name) else ""
            self.fail("C12", source, "unsafe/missing local link" + detail + ": " + reason)

    def run(self):
        for name in sorted(REQUIRED):
            self.regular(name, "C01")
        for folder, (order, version) in TOCS.items():
            self.toc(folder, order, version)
        names = set()
        for leaf in DASHBOARD:
            if leaf != "SelfTests.lua":
                text = self.text("CraftArmy/" + leaf, "C06")
                if text is not None:
                    names.update(re.findall(r"\b([A-Za-z_]\w*DB)\b", text))
        if names != {"CraftArmyDB"}:
            self.fail("C06", "CraftArmy", "production DB naming must be exactly CraftArmyDB (naming only)")
        for name in HYGIENE:
            text = self.text(name, "C07")
            if text is None:
                continue
            if not text.endswith("\n") or text.endswith("\n\n") or "\r" in text or "\0" in text:
                self.fail("C07", name, "invalid EOF/newline/content")
            if any(line != line.rstrip() for line in text.splitlines()):
                self.fail("C07", name, "trailing whitespace")
            if name != "TASKS.md" and PRIVATE_REFERENCE.search(text):
                self.fail("C07", name, "private/runtime path reference (value withheld)")
        capture = self.text("CraftArmy_GuideProbe/Capture.lua", "C08")
        if capture is not None and re.findall(r'probeVersion\s*=\s*"([^"]+)"', capture) != ["0.1.2-dev"]:
            self.fail("C08", "CraftArmy_GuideProbe/Capture.lua", "expected single accepted report provenance 0.1.2-dev")
        for name in sorted(self.visible):
            parts = PurePosixPath(name).parts
            if (len(parts) == 2 and parts[0].startswith("CraftArmy") and name.endswith(".toc")
                    and parts[0] not in ("CraftArmy_Diagnostics", "CraftArmy_GuideProbe")):
                text = self.text(name, "C09")
                if text is not None and re.search(r"CraftArmy_(?:GuideProbe|Diagnostics)", text, re.I):
                    self.fail("C09", name, "development addon referenced by production TOC")
        try:
            if POLICY.directory_names(self.root, "CraftArmy_GuideProbe") != frozenset((*PROBE, "CraftArmy_GuideProbe.toc")):
                self.fail("C10", "CraftArmy_GuideProbe", "unexpected development-addon contents")
        except (OSError, POLICY.Blocked) as exc:
            self.fail("C10", "CraftArmy_GuideProbe", "unsafe/unavailable directory: " + type(exc).__name__)
        for leaf in ("Core.lua", "Capture.lua", "Commands.lua"):
            name = "CraftArmy_GuideProbe/" + leaf
            text = self.text(name, "C10")
            if text is not None and re.search(r"\b(?:CraftArmyDB|CraftArmyDiagnosticsDB|loadfile|dofile|require|loadstring)\b|\b(?:io|os)\.", text):
                self.fail("C10", name, "persistent/import/external-runtime reference")
        doc = self.text(PROBE_DOC, "C11")
        if doc is None:
            self.fail("C11", PROBE_DOC, "operational safety guidance is unavailable or unreadable")
        else:
            for warning in WARNINGS:
                if warning not in doc:
                    self.fail("C11", PROBE_DOC, "missing operational warning: " + warning)
        for name in POLICY.CURRENT_DOCUMENTS:
            text = self.text(name, "C12")
            if text is not None:
                self.documents += 1
                for target in _links(text):
                    self.link(name, target)
        return {"findings": self.findings, "unverified": self.unverified,
                "documents": self.documents, "links": self.links}


def check(*, _root=None, _visible=None, _system=None, _ignored=None):
    """Private test injection only; CLI always uses ROOT and real visibility."""
    root = Path(_root) if _root is not None else ROOT
    try:
        visible = POLICY.visible_inputs(root, _system=_system) if _visible is None else frozenset(_visible)
        ignored = _ignored if _ignored is not None else (
            (lambda name: False) if _visible is not None else lambda name: POLICY.ignored_input(root, name))
        return _Check(root, visible, ignored).run()
    except (OSError, ValueError, POLICY.Blocked) as exc:
        return {"findings": [{"code": "INPUT", "path": ".", "message": "visibility/input failure: " + type(exc).__name__}],
                "unverified": [], "documents": 0, "links": 0}


def main(argv=None):
    if (sys.argv[1:] if argv is None else argv):
        print("Usage: python3 -B tools/check_current_structure.py (fixed repository root)", file=sys.stderr)
        return 2
    result = check()
    for finding in result["findings"]:
        label = "WARN" if finding.get("severity") == "warning" else "FAIL"
        print(label + " {code}: {path}: {message}".format(**finding), file=sys.stderr)
    for notice in result["unverified"]:
        target = " -> " + notice["target"] if "target" in notice else ""
        print("UNVERIFIED: " + notice["source"] + target + ": " + notice["reason"])
    print(f"Current structure: {len(result['findings'])} findings; {result['documents']}/{len(POLICY.CURRENT_DOCUMENTS)} allowlisted documents; {result['links']} inline links considered")
    print("Diagnostics remaining predicates: unchanged tools/check_diagnostics.py (not run here).")
    print("Structural only; excluded/unscoped targets explicitly unverified. No Lua/client/API/runtime/archive or universal link PASS.")
    return 1 if any(f.get("severity") != "warning" for f in result["findings"]) else 0


if __name__ == "__main__":
    sys.exit(main())
