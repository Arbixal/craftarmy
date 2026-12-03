#!/usr/bin/env python3
"""Read-only stdlib source-isolation/baseline check, NOT a release-archive check.

No shell, Git process, downloads, addon imports/execution, caches or output artifacts.
The frozen Git index is parsed as data; unsupported formats fail closed.
"""
from pathlib import Path, PurePosixPath
import hashlib
import fnmatch
import json
import os
import re
import struct
import sys

ROOT = Path(__file__).resolve().parent.parent
ORDER = ["Core.lua", "Capture.lua", "SelfTests.lua", "Commands.lua"]
OWNED = ["CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc"] + [
    "CraftArmy_GuideProbe/" + name for name in ORDER
] + ["tests/guide_probe.lua", "tools/check_guide_probe.py", "docs/guides/guide-probe-validation.md"]
CONTRACT = "420ea1d1519665d16bd1f9e84ff9e0e892f9edf1c2d898d4396887a0edb1e4a3"
PROTECTED = "44fb4a94b9770ec1cc40a9a3f5c8f32d25d7f84b5a6fdeb3ad442af8b283a3d3"
HEAD = "387d2d1d062fca55685c8269d5527143dde271d1"
INDEX = "a3f1e8e62dafa37b8ded83d05a41c0869ea9b321dbc3fb00880d82bea64ec698"
BASELINE_BODY = "df02a51da7c9923f7fc04aaeece22f590bed9fd0fdf9b41cd004551547e7f7be"
A1_BODY = "64d7e9af840beef917f40c1cc50333ca9ac6b4d3f3754f91f87c1d8487f4fff9"
B1_BODY = "835259f6e1407b97ee09c4457dbeed73fbcc9c343bffe07467efb3390d9b34ce"
C1_BODY = "3ce416ac3027653a4d69806cd02495dc5bd41a94f1044f5f0ab13edecec2462a"
C1_OUTSIDE_STATE = "16b95e5571e0153ac8f440989f61609f492cbcf6a5c321d822a0582c7bc14874"
C1_EXTRAS = {"docs/guides/g02-route-validation.md": "ba0a72e68b9e6f9f0b86c7dec4508e36ae434559502ab6e4a7f88ade0e6ab285",
             "docs/guides/g03-catalogue-evidence.md": "0ab715ddc1b68e5274a84d2b75858c68c4b4da20065f0b5bde7f5f70253e0ecc"}
C1_IDS = [1230016, 1230017, 1230018, 1230019, 1230020, 1230021, 1230022, 1230026,
          1230027, 1230028, 1230029, 1230030, 1230031, 1230032, 1230033, 1230034,
          1230035, 1230036, 1230037, 1230038, 1230039, 1230040, 1230041, 1230042,
          1230050, 1230055, 1230056, 1230057, 1230058]
IF01_EXTRA_PATHS = {"tests/interface_metadata.py", "docs/compatibility/interface-120107.md"}
# Historical comparisons ONLY: exact approved current bytes map to old evidence.
# digest() and current candidate/freeze outputs always retain raw byte identities.
IF01_HASH_TRANSITIONS = {
    "CraftArmy/CraftArmy.toc": (
        "7d5a0a06cff301c45a445757abbd4f22065883a487b19fac1da0d73d999d431b",
        "e523e62d48f87078397e48ddc70b9a0e60336615a81db0abf591b8c2e67ebf1c"),
    "CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc": (
        "7535ac339322765645ae0b27f3da926ccffc2baf3a30105c63683a82b9a99434",
        "d913edba17e97b123949058cd64e3b0904c42fb8d114fb3ebdbc4a155e269dc6"),
    "tools/check_dashboard.py": (
        "9d19bb77f193afb0e8d4043cb176c821bf9e31d6a0838d871b5ebb1cb25f3d2e",
        "06d3a025333f330c620e166f9dd88224e378633fc5d7991d1a8c784c24e672d8"),
}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def local_path(name):
    path = PurePosixPath(name)
    if path.is_absolute() or not path.parts or any(p in (".", "..") for p in path.parts) or "\\" in name:
        raise ValueError("unsafe relative manifest path")
    result = ROOT / name
    # Never follow a directory symlink to inspect external files.
    if not result.parent.resolve().is_relative_to(ROOT):
        raise ValueError("external manifest parent")
    return result


def digest(name):
    path = local_path(name)
    if path.is_symlink():
        return sha(str(path.readlink()).encode("utf-8"))
    return sha(path.read_bytes())


def baseline_digest(name):
    current = digest(name)
    transition = IF01_HASH_TRANSITIONS.get(name)
    if transition and current == transition[1]:
        return transition[0]
    return current


def current_interface(data):
    return data.startswith(b"## Interface: 120107\n") and data.count(b"## Interface:") == 1


def index_data():
    git = ROOT / ".git"
    if not git.is_dir() or git.is_symlink():
        raise ValueError("expected local .git directory; external worktree paths not authorized")
    data = (git / "index").read_bytes()
    if data[:4] != b"DIRC" or hashlib.sha1(data[:-20]).digest() != data[-20:]:
        raise ValueError("unsupported/corrupt Git index")
    version, count = struct.unpack_from(">II", data, 4)
    if version not in (2, 3):
        raise ValueError("unsupported Git index version (no fallback shell)")
    entries, position = [], 12
    for _ in range(count):
        start = position
        mode = struct.unpack_from(">I", data, start + 24)[0]
        oid = data[start + 40:start + 60].hex()
        flags = struct.unpack_from(">H", data, start + 60)[0]
        position = start + 62
        if flags & 0x4000:
            position += 2
        end = data.index(b"\0", position)
        name = data[position:end].decode("utf-8")
        local_path(name)
        entries.append((name, mode, oid, (flags >> 12) & 3))
        position = start + ((end + 1 - start + 7) // 8) * 8
    if len({entry[0] for entry in entries}) != len(entries):
        raise ValueError("duplicate/conflicted index paths")
    entries.sort()
    serialized = b"".join(f"{mode:06o} {oid} {stage}\t{name}".encode() + b"\0"
                          for name, mode, oid, stage in entries)
    head = (git / "HEAD").read_text(encoding="utf-8").strip()
    if head.startswith("ref: "):
        ref = head[5:]
        if not re.fullmatch(r"refs/[A-Za-z0-9_./-]+", ref) or ".." in ref:
            raise ValueError("unsafe HEAD ref")
        target = git / ref
        if target.exists():
            if not target.resolve().is_relative_to(git.resolve()):
                raise ValueError("external HEAD ref")
            head = target.read_text(encoding="utf-8").strip()
        else:
            packed = (git / "packed-refs").read_text(encoding="utf-8")
            matches = re.findall(r"^([0-9a-f]{40}) " + re.escape(ref) + r"$", packed, re.M)
            if len(matches) != 1:
                raise ValueError("HEAD ref unavailable")
            head = matches[0]
    return [entry[0] for entry in entries], sha(serialized), head


def untracked_paths(tracked):
    """Name-only walk; prune ignored dirs, never follow symlinks/read private files.

    Supports the simple rules in the frozen project .gitignore, not arbitrary Git
    ignore extensions/global config. Unexpected nested rules fail closed instead.
    """
    rules = []
    for source in (ROOT / ".gitignore", ROOT / ".git/info/exclude"):
        for line in source.read_text(encoding="utf-8").splitlines():
            if line and not line.startswith("#"):
                if "\\" in line or "**" in line or line != line.strip():
                    raise ValueError("unsupported ignore syntax")
                rules.append(line)

    def ignored(name, directory):
        result = False
        for rule in rules:
            negate = rule.startswith("!")
            pattern = rule[1:] if negate else rule
            rooted, dirs = pattern.startswith("/"), pattern.endswith("/")
            pattern = pattern.strip("/")
            if rooted or "/" in pattern:
                match = fnmatch.fnmatchcase(name, pattern)
                if dirs:
                    match = directory and match or name.startswith(pattern + "/")
            else:
                parts = name.split("/") if directory or not dirs else name.split("/")[:-1]
                match = any(fnmatch.fnmatchcase(part, pattern) for part in parts)
            if match:
                result = not negate
        return result

    found = set()
    for parent, dirs, files in os.walk(ROOT, followlinks=False):
        for entry in list(dirs):
            path = Path(parent) / entry
            name = path.relative_to(ROOT).as_posix()
            if name == ".git" or ignored(name, True):
                dirs.remove(entry)
            elif path.is_symlink():
                dirs.remove(entry)
                if name not in tracked:
                    found.add(name)
        for entry in files:
            name = (Path(parent) / entry).relative_to(ROOT).as_posix()
            if entry == ".gitignore" and name != ".gitignore":
                raise ValueError("unexpected nested ignore rules")
            if name not in tracked and not ignored(name, False):
                found.add(name)
    return found


def check():
    errors = []
    task_bytes = (ROOT / "TASKS.md").read_bytes()
    text = task_bytes.decode("utf-8")
    c1 = re.search(rb"<!-- GP01_C1_START -->\n(.*?)<!-- GP01_C1_END -->", task_bytes, re.S)
    if (task_bytes.count(b"<!-- GP01_C1_START -->") != 1 or
            task_bytes.count(b"<!-- GP01_C1_END -->") != 1 or not c1 or sha(c1[1]) != C1_BODY):
        errors.append("immutable PRIMARY-owned GP01-C1.1 contract missing/changed")
    outside = re.sub(rb"(<!-- GP01_C1_END -->)\n.*?(<!-- GP01_RUN_STATE_END -->)",
                     rb"\1\n\2", task_bytes, flags=re.S)
    if sha(outside) != C1_OUTSIDE_STATE:
        errors.append("TASKS changed outside ONLY the C1 run-state body")
    packets = re.findall(rb"```json\n(.*?)\n```", task_bytes, re.S)
    if len(packets) != 6 or sha(b"".join(packets)) != "8a1ceb7abd625f3e7cd74db98965293beb66cd62f9384ebb71f685c61eff98ac":
        errors.append("six preserved TASKS JSON bodies changed")
    for packet in packets:
        json.loads(packet)
    for name, expected_hash in C1_EXTRAS.items():
        if digest(name) != expected_hash:
            errors.append("immutable G02/G03 report changed: " + name)
    a1 = re.search(rb"<!-- GP01_A1_START -->\n(.*?)<!-- GP01_A1_END -->", task_bytes, re.S)
    if (task_bytes.count(b"<!-- GP01_A1_START -->") != 1 or
            task_bytes.count(b"<!-- GP01_A1_END -->") != 1 or not a1 or sha(a1[1]) != A1_BODY):
        errors.append("immutable PRIMARY-owned GP01-A1 contract body missing/changed")
    elif not (task_bytes.index(b"<!-- GP01_RUN_STATE_START -->") < a1.start() < a1.end() <
              task_bytes.index(b"<!-- GP01_RUN_STATE_END -->")):
        errors.append("GP01-A1 must remain inside its approved run-state location")
    b1 = re.search(rb"<!-- GP01_B1_START -->\n(.*?)<!-- GP01_B1_END -->", task_bytes, re.S)
    if (task_bytes.count(b"<!-- GP01_B1_START -->") != 1 or
            task_bytes.count(b"<!-- GP01_B1_END -->") != 1 or not b1 or sha(b1[1]) != B1_BODY):
        errors.append("immutable PRIMARY-owned GP01-B1 contract body missing/changed")
    elif not (task_bytes.index(b"<!-- GP01_RUN_STATE_START -->") < b1.start() < b1.end() <
              task_bytes.index(b"<!-- GP01_RUN_STATE_END -->")):
        errors.append("GP01-B1 must remain inside its approved run-state location")
    match = re.search(r"<!-- GP01_BASELINE_START -->\n```json\n(.*?)\n```\n<!-- GP01_BASELINE_END -->", text, re.S)
    if not match:
        return ["missing frozen GP01 baseline"]
    baseline = json.loads(match[1])
    body = re.search(r"<!-- GP01_BASELINE_START -->\n(.*?)<!-- GP01_BASELINE_END -->", text, re.S)[1]
    if sha(body.encode()) != BASELINE_BODY:
        errors.append("frozen baseline marker body changed")
    for name in ("BASELINE", "RUN_STATE"):
        pattern = r"(<!-- GP01_" + name + r"_START -->)\n.*?(<!-- GP01_" + name + r"_END -->)"
        if len(re.findall(pattern, text, re.S)) != 1:
            errors.append("missing/duplicate normalization markers")
        text = re.sub(pattern, r"\1\n\2", text, flags=re.S)
    if sha(text.encode()) != CONTRACT or baseline["normalizedTASKSSHA256"] != CONTRACT:
        errors.append("TASKS immutable contract/outside-run-state changed")
    if (baseline["protectedManifestSHA256"], baseline["head"], baseline["indexEntriesSHA256"]) != (PROTECTED, HEAD, INDEX):
        errors.append("frozen baseline identities changed")
    if set(baseline["ownedNewPaths"]) != set(OWNED):
        errors.append("baseline new-file manifest changed")
    tracked, index_hash, head = index_data()
    if len(tracked) != baseline["trackedCount"] or sha(("\0".join(tracked) + "\0").encode()) != baseline["trackedPathsSHA256"]:
        errors.append("tracked path set changed")
    if index_hash != INDEX or head != HEAD:
        errors.append("HEAD/index entries changed")
    expected_untracked = (set(OWNED) | set(baseline["protectedExtraPaths"]) | set(C1_EXTRAS) | IF01_EXTRA_PATHS) - set(tracked)
    if untracked_paths(set(tracked)) != expected_untracked:
        errors.append("exact untracked path set changed (name-only local-ignore scope check)")
    protected = sorted((set(tracked) | set(baseline["protectedExtraPaths"])) - {"TASKS.md"})
    if len(protected) != 227 or sha("".join(p + "\0" + baseline_digest(p) + "\n" for p in protected).encode()) != PROTECTED:
        errors.append("protected dirty-baseline file identity changed")
    for name, expected in baseline["initialExplicitHashes"].items():
        if baseline_digest(name) != expected:
            errors.append("protected explicit identity changed: " + name)
    for name in OWNED + sorted(IF01_EXTRA_PATHS) + ["TASKS.md"]:
        path = local_path(name)
        if path.is_symlink() or not path.is_file():
            errors.append("missing/non-regular owned file: " + name)
            continue
        data = path.read_bytes()
        content = data.decode("utf-8")
        if not data.endswith(b"\n") or data.endswith(b"\n\n") or b"\r" in data or "\0" in content:
            errors.append("invalid EOF/newline/content: " + name)
        if any(line != line.rstrip() for line in content.splitlines()):
            errors.append("trailing whitespace: " + name)
        owned_content = content if name != "TASKS.md" else re.search(
            r"<!-- GP01_RUN_STATE_START -->\n(.*?)<!-- GP01_RUN_STATE_END -->", content, re.S)[1]
        if re.search(r"/(?:home|Users)/[A-Za-z0-9_]|[A-Z]:\\[A-Za-z0-9_]|(?:WTF/Account|SavedVariables)/[A-Za-z0-9_]", owned_content):
            errors.append("private/runtime path reference in owned file: " + name)
    if any(local_path(name).is_symlink() or not local_path(name).is_file() for name in OWNED):
        return errors  # Do not follow a missing/replaced/symlink TOC or source afterward.
    for name in ("CraftArmy/CraftArmy.toc", "CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc", OWNED[0]):
        if not current_interface(local_path(name).read_bytes()):
            errors.append("expected one first Interface: 120107 header: " + name)
    toc = local_path(OWNED[0]).read_text(encoding="utf-8")
    metadata, files = {}, []
    for line in toc.splitlines():
        if line.startswith("##"):
            key, sep, value = line[2:].partition(":")
            key, value = key.strip(), value.strip()
            if not sep or key in metadata:
                errors.append("duplicate/malformed TOC metadata")
            metadata[key] = value
        elif line.strip():
            files.append(line.strip())
    expected = {"Interface": "120107", "Title": "CraftArmy Guide Probe (Development Only)", "Version": "0.1.2-dev",
                "Notes": "Development-only manual read-only, session-only probe; excluded from production release archives.",
                "X-CraftArmy-DevelopmentOnly": "1"}
    if metadata != expected or files != ORDER:
        errors.append("TOC must match exact development-only metadata/order, with no persistence/dependencies/loading directives")
    capture = (ROOT / "CraftArmy_GuideProbe/Capture.lua").read_text(encoding="utf-8")
    core = (ROOT / "CraftArmy_GuideProbe/Core.lua").read_text(encoding="utf-8")
    if re.findall(r'probeVersion\s*=\s*"([^"]+)"', capture) != ["0.1.2-dev"]:
        errors.append("report provenance must match development-only TOC version0.1.2-dev")
    if "if fields > 500 then" not in core or "if bytes > 64512 then" not in core:
        errors.append("model must reserve12fields/1024bytes inside unchanged export limits")
    for token in ("apiReads", "projections", "listSteps", "encodedNodes", "orders_scan", "orders_project", "publish"):
        if token not in capture:
            errors.append("missing fixed B1 diagnostic counter/phase: " + token)
    inventory = re.search(r"local CANDIDATES = \{([\d,\s]+)\}", capture)
    ids = [int(n) for n in re.findall(r"\d+", inventory[1])] if inventory else []
    g03 = local_path("docs/guides/g03-catalogue-evidence.md").read_text(encoding="utf-8")
    if ids != C1_IDS or ids != [int(n) for n in re.findall(r"^\| [1-8] \| (\d+) \|", g03, re.M)]:
        errors.append("C1 inventory must match exact29 ascending G03 IDs")
    for token in ('kind == "catalogue" and not C.Integer(id, 1, 8)',
                  'model.inventoryVersion, model.page, model.pageCount, model.candidateTotal = 1, j.page, 8, 29',
                  '(j.page - 1) * 4 + 1', 'math.min(first + 3, #CANDIDATES)',
                  'curated candidates; not exhaustive', 'model.processedCount = model.processedCount + 1',
                  '{"relativeDifficulty", "difficulty"}', '{"sourceType", "int"}', '{"categoryID", "int"}',
                  'kind == "difficulty" and C.Integer(value, 0, 3)',
                  'j.frameReads >= 1', 'j.frameLocal >= 8', 'j.units >= 512', 'value - j.frameStart > 100'):
        if token not in capture:
            errors.append("missing C1 page/field/shared-budget structure: " + token)
    commands = local_path("CraftArmy_GuideProbe/Commands.lua").read_text(encoding="utf-8")
    if 'catalogue <1..8>' not in commands or 'verb == "catalogue" and 8 or nil' not in commands:
        errors.append("missing bounded catalogue parser/help integration")
    tests = local_path("CraftArmy_GuideProbe/SelfTests.lua").read_bytes()
    # Additive C1 fixtures only; exactly one necessary old version assertion change.
    before = tests.split(b"-- C1 capture checkpoint:")[0]
    tail = tests.rsplit(b"function NS.NewSelfTests()", 1)
    retained = before + b"function NS.NewSelfTests()" + tail[-1]
    retained = retained.replace(b'eq(model.probeVersion, "0.1.2-dev")', b'eq(model.probeVersion, "0.1.1-dev")')
    if sha(retained) != "ae1f56ecfa5f1ffd8ee35a8e156c092950d43f69cc19d36eeaeda92e931bfb89":
        errors.append("original414 fixtures/helpers/runner changed beyond necessary version expectation")
    reviewed = tests.split(b"-- C1-R1 additive correction regressions:")[0] + b"function NS.NewSelfTests()" + tail[-1]
    if sha(reviewed) != "a5b67cb7cdb5c0c71410e7df289427e4208fca24fc014f1d542c536789fbcf9a":
        errors.append("reviewed766 fixture bodies/helpers/runner changed (C1-R1 must be additive)")
    for folder in ROOT.glob("CraftArmy*"):
        if not folder.is_dir() or folder.name in ("CraftArmy_Diagnostics", "CraftArmy_GuideProbe"):
            continue
        for path in folder.glob("*.toc"):
            if re.search(r"CraftArmy_(?:GuideProbe|Diagnostics)", path.read_text(encoding="utf-8"), re.I):
                errors.append("development addon referenced by production TOC: " + path.relative_to(ROOT).as_posix())
    for folder in (ROOT / "CraftArmy_GuideProbe",):
        if {p.name for p in folder.iterdir()} != set(ORDER + ["CraftArmy_GuideProbe.toc"]):
            errors.append("unexpected development-addon contents")
    for name in ("Core.lua", "Capture.lua", "Commands.lua"):
        code = (ROOT / "CraftArmy_GuideProbe" / name).read_text(encoding="utf-8")
        if re.search(r"\b(?:CraftArmyDB|CraftArmyDiagnosticsDB|loadfile|dofile|require|loadstring)\b|\b(?:io|os)\.", code):
            errors.append("persistent/import/external-runtime reference in probe runtime: " + name)
    doc = (ROOT / "docs/guides/guide-probe-validation.md").read_text(encoding="utf-8")
    for token in ("DEVELOPMENT ONLY", "excluded from production release archives", "No release archive", "UNVERIFIED", "installation", "native"):
        if token not in doc:
            errors.append("missing development/native gate documentation: " + token)
    return errors


if __name__ == "__main__":
    try:
        failures = check()
    except (OSError, ValueError, KeyError, struct.error, UnicodeError) as exc:
        failures = ["structural/baseline input unavailable or invalid: " + type(exc).__name__]
    for failure in failures:
        print("FAIL: " + failure, file=sys.stderr)
    if failures:
        sys.exit(1)
    print("PASS: current120107 headers on all three TOCs; exact development-only TOC/order/no persistence/no dependencies; eight probe and two IF01 files UTF-8/whitespace/EOF")
    print("PASS: immutable GP01-A1/GP01-B1/GP01-C1.1 and original baseline; 227 historical-normalized identities (exact three IF01 transitions only; digest remains raw); normalized TASKS/C1-only run-state writes; G02/G03/six JSON bodies; tracked paths/HEAD/index unchanged")
    print("PASS: 0.1.2-dev TOC/report provenance; C1 fixed29 IDs/eight pages/parser/fields/shared quotas; original414 fixture reconstruction (one version assertion update); exact untracked set (name-only local-ignore check)")
    print("PASS: source isolation from production TOCs; no release archive exists or was built/checked")
    print("Structural only: no Lua execution, target-client API evidence, native validation or release-package certification")
