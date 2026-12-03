#!/usr/bin/env python3
"""IF01 pure stdlib metadata matrix. No repository writes or native/API evidence.

All negative bytes and hash substitutions live only in memory. Load inspected
structural tools as definitions; do not invoke a shell, game, network or addon.
"""
from contextlib import contextmanager
import hashlib
from pathlib import Path
import re
import runpy
import sys
from unittest.mock import patch

ROOT = Path(__file__).resolve().parent.parent
PROBE = runpy.run_path(str(ROOT / "tools/check_guide_probe.py"), run_name="metadata_probe")
DASH = runpy.run_path(str(ROOT / "tools/check_dashboard.py"), run_name="metadata_dashboard")
DIAG = runpy.run_path(str(ROOT / "tools/check_diagnostics.py"), run_name="metadata_diagnostics")
PG = PROBE["check"].__globals__
CURRENT, OLD = b"## Interface: 120107\n", b"## Interface: 120105\n"
TOCS = {
    "CraftArmy/CraftArmy.toc": (
        "7d5a0a06cff301c45a445757abbd4f22065883a487b19fac1da0d73d999d431b",
        "e523e62d48f87078397e48ddc70b9a0e60336615a81db0abf591b8c2e67ebf1c"),
    "CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc": (
        "7535ac339322765645ae0b27f3da926ccffc2baf3a30105c63683a82b9a99434",
        "d913edba17e97b123949058cd64e3b0904c42fb8d114fb3ebdbc4a155e269dc6"),
    "CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc": (
        "b35415ce54126220fc7446e9003c04847beba226148b406cf789f44123069e45",
        "b4d80d6ba419b2bfaa993fc7ed8cd9e5ef7a76a7f41c299c1ac4247375ea0103"),
}
TRANSITIONS = {name: pair for name, pair in TOCS.items() if "GuideProbe" not in name}
TRANSITIONS["tools/check_dashboard.py"] = (
    "9d19bb77f193afb0e8d4043cb176c821bf9e31d6a0838d871b5ebb1cb25f3d2e",
    "06d3a025333f330c620e166f9dd88224e378633fc5d7991d1a8c784c24e672d8")
RUNTIME = "b85670ef2842f138bfc762397e4fa71f7cc7d8053e6af03a4bcaac2a38c7e068"
cases = []


def sha(data):
    return hashlib.sha256(data).hexdigest()


def case(name, fn):
    cases.append((name, fn))


def eq(actual, expected):
    assert actual == expected, f"{actual!r} != {expected!r}"


@contextmanager
def memory_bytes(overrides):
    """Intercept only named repository reads; never write/replace real files."""
    replacements = {ROOT / name: data for name, data in overrides.items()}
    raw_bytes, raw_text = Path.read_bytes, Path.read_text

    def read_bytes(path):
        return replacements[path] if path in replacements else raw_bytes(path)

    def read_text(path, *args, **kwargs):
        if path in replacements:
            return replacements[path].decode("utf-8")
        return raw_text(path, *args, **kwargs)

    with patch.object(Path, "read_bytes", read_bytes), patch.object(Path, "read_text", read_text):
        yield


def rejected(errors, token):
    assert any(token in error for error in errors), (token, errors)


def runtime_paths():
    return sorted(p.relative_to(ROOT).as_posix() for folder in
                  ("CraftArmy", "CraftArmy_Diagnostics", "CraftArmy_GuideProbe")
                  for p in (ROOT / folder).glob("*.lua"))


def runtime_unchanged():
    paths = runtime_paths()
    eq(len(paths), 19)
    eq(sha("".join(name + "\0" + sha((ROOT / name).read_bytes()) + "\n" for name in paths).encode()), RUNTIME)
    eq(sha((ROOT / "CraftArmy_GuideProbe/SelfTests.lua").read_bytes()),
       "e5f2f796966ea20a404d36f17fa54ef0cfd7660d2a2213452f2bfd1790ba3ae7")


def definitions_unchanged():
    eq(PROBE["IF01_HASH_TRANSITIONS"], TRANSITIONS)
    eq(PROBE["IF01_EXTRA_PATHS"], {"tests/interface_metadata.py", "docs/compatibility/interface-120107.md"})
    eq(PROBE["PROTECTED"], "44fb4a94b9770ec1cc40a9a3f5c8f32d25d7f84b5a6fdeb3ad442af8b283a3d3")
    eq(PROBE["CONTRACT"], "420ea1d1519665d16bd1f9e84ff9e0e892f9edf1c2d898d4396887a0edb1e4a3")


case("exact three transition entries/two extras/original manifest constants", definitions_unchanged)
case("all nineteen Lua including all793 old fixture source bytes unchanged", runtime_unchanged)
case("current diagnostic structural check", lambda: eq(DIAG["check"](), []))
case("current dashboard structural check", lambda: eq(DASH["check"]()[0], []))
case("current probe structural/historical protection check", lambda: eq(PROBE["check"](), []))

for name, (old_hash, new_hash) in TOCS.items():
    def positive(name=name, old_hash=old_hash, new_hash=new_hash):
        data = (ROOT / name).read_bytes()
        eq(PROBE["current_interface"](data), True)
        eq(sha(data), new_hash)
        eq(sha(data.replace(CURRENT, OLD, 1)), old_hash)
        # Exact inverse means versions, load order, DB/notes/dev boundaries unchanged.
        eq(PROBE["digest"](name), new_hash)
    case("exact header-only transition/version/order unchanged " + name, positive)

    mutations = {
        "missing": lambda b: b[len(CURRENT):],
        "old": lambda b: b.replace(CURRENT, OLD, 1),
        "wrong": lambda b: b.replace(CURRENT, b"## Interface: 120106\n", 1),
        "duplicate": lambda b: CURRENT + b,
        "duplicate old": lambda b: b + OLD,
        "not first": lambda b: b"# comment\n" + b,
        "malformed space": lambda b: b.replace(CURRENT, b"## Interface:120107\n", 1),
    }
    for mode, mutate in mutations.items():
        def invalid_header(name=name, mutate=mutate):
            data = mutate((ROOT / name).read_bytes())
            eq(PROBE["current_interface"](data), False)
            with memory_bytes({name: data}):
                rejected(PROBE["check"](), "expected one first Interface: 120107 header: " + name)
        case("in-memory current-header rejection " + name + " " + mode, invalid_header)

    for mode in ("version", "load order", "extra byte"):
        def drift(name=name, mode=mode):
            data = (ROOT / name).read_bytes()
            if mode == "version":
                data = re.sub(rb"(?m)^## Version: .*", b"## Version: 9.9-fixture", data)
            elif mode == "load order":
                data = data.replace(b"Core.lua\n", b"Commands.lua\n", 1)
            else:
                data += b"# extra byte drift\n"
            eq(PROBE["current_interface"](data), True)
            with memory_bytes({name: data}):
                token = "TOC must match exact" if "GuideProbe" in name else "protected dirty-baseline"
                rejected(PROBE["check"](), token)
        case("in-memory non-header drift rejection " + name + " " + mode, drift)


diagnostic_name = "CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc"


class BytesOnly:
    def __init__(self, data):
        self.data = data

    def read_bytes(self):
        return self.data

    def is_symlink(self):
        return False


def diagnostic_positive():
    data = (ROOT / diagnostic_name).read_bytes()
    eq(sha(DASH["diagnostic_baseline_bytes"](diagnostic_name, BytesOnly(data))), TOCS[diagnostic_name][0])
    # Nonlisted names are never rewritten even with identical diagnostic bytes.
    eq(DASH["diagnostic_baseline_bytes"]("not-listed.toc", BytesOnly(data)), data)


case("diagnostic historical reconstruction exact; other paths raw", diagnostic_positive)
for mode, mutate in dict(mutations, extra=lambda b: b + b"# extra\n").items():
    def diagnostic_negative(mutate=mutate):
        data = mutate((ROOT / diagnostic_name).read_bytes())
        assert sha(DASH["diagnostic_baseline_bytes"](diagnostic_name, BytesOnly(data))) != TOCS[diagnostic_name][0]
        with memory_bytes({diagnostic_name: data}):
            rejected(DASH["check"]()[0], "diagnostic baseline changed")
    case("diagnostic reconstruction cannot hide " + mode, diagnostic_negative)

for name, (old_hash, new_hash) in TRANSITIONS.items():
    for raw in (new_hash, old_hash, "0" * 64, "f" * 64):
        def mapped(name=name, old_hash=old_hash, new_hash=new_hash, raw=raw):
            with patch.dict(PG, {"digest": lambda requested: raw}):
                eq(PROBE["baseline_digest"](name), old_hash if raw == new_hash else raw)
        case("exact path/hash mapping " + name + " " + raw[:8], mapped)
    for unlisted in ("CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc", "CraftArmy/Core.lua", "unknown.toc"):
        def no_exemption(unlisted=unlisted, new_hash=new_hash):
            with patch.dict(PG, {"digest": lambda requested: new_hash}):
                eq(PROBE["baseline_digest"](unlisted), new_hash)
        case("no unlisted exemption " + unlisted + " " + new_hash[:8], no_exemption)
    for other, (_, other_new) in TRANSITIONS.items():
        if name == other:
            continue
        def wrong_path(name=name, other_new=other_new):
            with patch.dict(PG, {"digest": lambda requested: other_new}):
                eq(PROBE["baseline_digest"](name), other_new)
        case("no cross-path exemption " + name + " " + other, wrong_path)

for name in TRANSITIONS:
    def raw_stays_raw(name=name):
        data = (ROOT / name).read_bytes()
        eq(PROBE["digest"](name), sha(data))
        with patch.dict(PG, {"local_path": lambda requested: BytesOnly(data + b"# in-memory drift\n")}):
            eq(PROBE["digest"](name), sha(data + b"# in-memory drift\n"))
            eq(PROBE["baseline_digest"](name), sha(data + b"# in-memory drift\n"))
    case("rawdigest never historical and changed bytes never exempt " + name, raw_stays_raw)

for name in runtime_paths():
    def frozen_negative(name=name):
        with memory_bytes({name: (ROOT / name).read_bytes() + b"-- memory-only drift\n"}):
            try:
                runtime_unchanged()
            except AssertionError:
                return
            raise AssertionError("runtime byte drift was not detected")
    case("runtime immutability detects memory-only drift " + name, frozen_negative)


def dashboard_current_metadata():
    name = "CraftArmy/CraftArmy.toc"
    data = (ROOT / name).read_bytes()
    for marker in (b"", OLD, b"## Interface: 120106\n", CURRENT + CURRENT):
        with memory_bytes({name: data.replace(CURRENT, marker, 1)}):
            assert DASH["check"]()[0], "dashboard accepted invalid current Interface"


case("dashboard rejects missing/old/wrong/duplicate current metadata", dashboard_current_metadata)


def outside_state():
    data = (ROOT / "TASKS.md").read_bytes()
    normalized = re.sub(rb"\*\*IF01 Run state.*?(?=<!-- GP01_RUN_STATE_END -->)", b"**IF01 Run state\n", data, flags=re.S)
    eq(sha(normalized), "2e39acab0603333f0d72ff50d37c61307c55c98ef72b68f06a5fd7164b712103")


case("all TASKS bytes outside IF01state frozen", outside_state)


if __name__ == "__main__":
    failures = []
    for name, fn in cases:
        try:
            fn()
        except Exception as exc:
            failures.append((name, exc))
    for name, exc in failures:
        print(f"FAIL {name}: {type(exc).__name__}: {exc}", file=sys.stderr)
    print(f"{len(cases) - len(failures)}/{len(cases)} IF01 pure metadata cases passed; native behavior UNVERIFIED")
    if failures:
        sys.exit(1)
