#!/usr/bin/env python3
"""Current C01-C13 regressions: temporary authored fixtures, no old validator execution."""
from contextlib import redirect_stderr, redirect_stdout
import importlib.util
import io
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parent.parent
SPEC = importlib.util.spec_from_file_location("current_structure", ROOT / "tools/check_current_structure.py")
CHECK = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(CHECK)

# Authored independently: no copying checker constants or reading candidate addon/docs.
DOCUMENTS = (
    "PLAN.md", "TASKS.md", "README.md", "AGENTS.md", "docs/testing.md", "tools/README.md",
    "docs/dashboard/README.md", "docs/dashboard/schema.md", "docs/diagnostics/README.md",
    "docs/guides/guide-probe-validation.md", "docs/references/test-categorisation.md",
)
MANIFESTS = {
    "CraftArmy": ("Core", "Storage", "Data", "Knowledge", "Collectors", "KnowledgeCheck",
                  "Details", "ViewModel", "Dashboard", "SelfTests", "Commands"),
    "CraftArmy_Diagnostics": ("Core", "Probes", "SelfTests", "Commands"),
    "CraftArmy_GuideProbe": ("Core", "Capture", "SelfTests", "Commands"),
}
TOC_TEXT = {
    "CraftArmy": "## Interface: 120107\n## Title: CraftArmy\n## Version: 0.2.0-mvp\n## SavedVariables: CraftArmyDB\n",
    "CraftArmy_Diagnostics": "## Interface: 120107\n## Title: CraftArmy Diagnostics\n## Version: 0.1.1-diagnostic\n## SavedVariables: CraftArmyDiagnosticsDB\n",
    "CraftArmy_GuideProbe": (
        "## Interface: 120107\n## Title: CraftArmy Guide Probe (Development Only)\n## Version: 0.1.2-dev\n"
        "## Notes: Development-only manual read-only, session-only probe; excluded from production release archives.\n"
        "## X-CraftArmy-DevelopmentOnly: 1\n"
    ),
}


class Fixture:
    def __init__(self, root):
        self.root, self.files = root, {}
        for name in DOCUMENTS:
            self.put(name, "# Fixture\n")
        self.put("docs/guides/guide-probe-validation.md", "# DEVELOPMENT ONLY\n"
                 "excluded from production release archives. No release archive\n"
                 "UNVERIFIED installation native\n")
        for folder, leaves in MANIFESTS.items():
            self.put(folder + "/" + folder + ".toc", TOC_TEXT[folder] + "".join(n + ".lua\n" for n in leaves))
            for leaf in leaves:
                self.put(folder + "/" + leaf + ".lua", "-- fixture\n")
        self.put("CraftArmy/Core.lua", "local db = CraftArmyDB\n")
        self.put("CraftArmy/SelfTests.lua", "local sentinel = OtherFixtureDB\n")
        self.put("CraftArmy_GuideProbe/Capture.lua", 'local model = { probeVersion = "0.1.2-dev" }\n')
        for name in ("tests/dashboard.lua", "tests/guide_probe.lua", "tests/run.lua",
                     "tools/check_dashboard.py", "tools/check_guide_probe.py", "tools/check_diagnostics.py",
                     "tests/interface_metadata.py", "tools/check_current_structure.py", "tests/test_current_structure.py",
                     "docs/dashboard/evidence.md", "docs/diagnostics/evidence.md", "docs/compatibility/interface-120107.md"):
            self.put(name, "historical/fixture presence only\n")

    def put(self, name, value):
        data = value.encode() if isinstance(value, str) else value
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
        self.files[name] = data

    def result(self, visible=None, ignored=()):
        return CHECK.check(_root=self.root, _visible=self.files if visible is None else visible,
                           _ignored=lambda name: name in ignored)


class CurrentStructureTests(unittest.TestCase):
    variants = 0

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="current-structure-")
        self.addCleanup(self.temp.cleanup)
        self.fixture = Fixture(Path(self.temp.name))

    def reject(self, code, path=None):
        result = self.fixture.result()
        matches = [f for f in result["findings"] if f["code"] == code and (path is None or f["path"] == path)]
        self.assertTrue(matches, result)
        type(self).variants += 1
        return result

    def test_independent_positive_and_exact_allowlist(self):
        self.assertEqual(CHECK.POLICY.CURRENT_DOCUMENTS, DOCUMENTS)
        result = self.fixture.result()
        self.assertEqual(result["findings"], [])
        self.assertEqual(result["documents"], 11)
        self.assertEqual(result["unverified"], [])

    def test_each_required_file_missing(self):
        # Explicitly enumerate current and preserved required paths independently.
        names = ["CraftArmy/" + n + ".lua" for n in MANIFESTS["CraftArmy"]]
        names += ["CraftArmy/CraftArmy.toc", "tests/dashboard.lua", "tools/check_dashboard.py",
                  "docs/dashboard/README.md", "docs/dashboard/schema.md", "docs/dashboard/evidence.md"]
        names += ["CraftArmy_GuideProbe/" + n + ".lua" for n in MANIFESTS["CraftArmy_GuideProbe"]]
        names += ["CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc", "tests/guide_probe.lua",
                  "tools/check_guide_probe.py", "docs/guides/guide-probe-validation.md",
                  "tests/interface_metadata.py", "docs/compatibility/interface-120107.md", "TASKS.md",
                  "tools/check_current_structure.py", "tests/test_current_structure.py"]
        for name in names:
            with self.subTest(name=name):
                path = self.fixture.root / name
                path.unlink()
                self.reject("C01", name)
                path.write_bytes(self.fixture.files[name])

    def test_all_three_header_matrices(self):
        header = b"## Interface: 120107\n"
        for folder in MANIFESTS:
            name = folder + "/" + folder + ".toc"
            original = self.fixture.files[name]
            changes = {
                "missing": original[len(header):], "old": original.replace(header, b"## Interface: 120105\n", 1),
                "wrong": original.replace(header, b"## Interface: 120106\n", 1),
                "duplicate": header + original, "duplicate old": original + b"## Interface: 120105\n",
                "not first": b"# comment\n" + original,
                "malformed space": original.replace(header, b"## Interface:120107\n", 1),
                "BOM": b"\xef\xbb\xbf" + original, "CR": original.replace(b"\n", b"\r\n"),
                "invalid UTF8": original + b"\xff", "no final newline": original.rstrip(b"\n"),
            }
            for mode, data in changes.items():
                with self.subTest(folder=folder, mode=mode):
                    self.fixture.put(name, data)
                    self.reject("C02", name)
            self.fixture.put(name, original)

    def test_metadata_versions_duplicates_and_development_exact_values(self):
        for folder in MANIFESTS:
            name = folder + "/" + folder + ".toc"
            original = self.fixture.files[name]
            version_line = next(line for line in original.splitlines(keepends=True) if line.startswith(b"## Version:"))
            for data in (original.replace(version_line, b"## Version: 9.9-fixture\n"),
                         original + version_line, original + b"## Broken\n"):
                self.fixture.put(name, data)
                self.reject("C03", name)
            self.fixture.put(name, original)
        for folder in ("CraftArmy", "CraftArmy_GuideProbe"):
            name = folder + "/" + folder + ".toc"
            original = self.fixture.files[name]
            for line in original.splitlines(keepends=True):
                if not line.startswith(b"##"):
                    continue
                key = line.split(b":", 1)[0]
                with self.subTest(folder=folder, key=key):
                    self.fixture.put(name, original + line)
                    self.reject("C03", name)
                    if key != b"## Interface":
                        self.fixture.put(name, original.replace(line, key + b": \n"))
                        self.reject("C05" if key == b"## SavedVariables" else "C03", name)
            self.fixture.put(name, original)
        name = "CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc"
        original = self.fixture.files[name]
        self.fixture.put(name, original + b"## Unknown: value\n")
        self.reject("C03", name)

    def test_manifest_changes_and_unsafe_entries_each_addon(self):
        for folder in MANIFESTS:
            name = folder + "/" + folder + ".toc"
            original = self.fixture.files[name]
            for extra in (b"Missing.lua\n", b"Core.lua\n", b"../outside.lua\n", b"/outside.lua\n",
                          b"..\\outside.lua\n", b"nested/../Core.lua\n"):
                with self.subTest(folder=folder, extra=extra):
                    self.fixture.put(name, original + extra)
                    self.reject("C04")
            for data in (original.replace(b"Core.lua\n", b""),
                         original.replace(b"Core.lua\n", b"TEMP\n").replace(b"Commands.lua\n", b"Core.lua\n").replace(b"TEMP\n", b"Commands.lua\n")):
                self.fixture.put(name, data)
                self.reject("C04", name)
            self.fixture.put(name, original)

    def test_db_dependencies_and_placeholders(self):
        name = "CraftArmy/CraftArmy.toc"
        original = self.fixture.files[name]
        mutations = [original.replace(b"CraftArmyDB", b"OtherDB")]
        mutations += [original + ("## " + k + ": Other\n").encode() for k in
                      ("SavedVariablesPerCharacter", "Dependencies", "RequiredDeps", "OptionalDeps", "LoadWith")]
        mutations += [original + ("## Notes: " + value + "\n").encode() for value in
                      ("@TOKEN@", "TODO", "TBD", "PLACEHOLDER", "<fill>")]
        for data in mutations:
            self.fixture.put(name, data)
            self.reject("C05", name)
        self.fixture.put(name, original)
        name = "CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc"
        original = self.fixture.files[name]
        for key in ("SavedVariables", "SavedVariablesPerCharacter", "Dependencies", "RequiredDeps", "OptionalDeps", "LoadWith"):
            self.fixture.put(name, original + ("## " + key + ": Other\n").encode())
            self.reject("C03", name)

    def test_production_db_scan_excludes_fixture_sentinels(self):
        self.assertEqual(self.fixture.result()["findings"], [])
        for data in ("local db = WrongDB\n", "local db = CraftArmyDB; local bad = ExtraDB\n", "-- no database\n"):
            self.fixture.put("CraftArmy/Core.lua", data)
            self.reject("C06", "CraftArmy")

    def test_hygiene_and_private_reference_matrices(self):
        for name in ("CraftArmy_GuideProbe/Core.lua", "tests/guide_probe.lua", "TASKS.md"):
            original = self.fixture.files[name]
            for data in (original.rstrip(b"\n"), original + b"\n", original + b"x \n", original + b"\0\n", original.replace(b"\n", b"\r\n")):
                self.fixture.put(name, data)
                self.reject("C07", name)
            self.fixture.put(name, original + b"\xff\n")
            self.reject("C07", name)
            self.fixture.put(name, original)
        for sample in ("/home/fixture/private", "/Users/fixture/private", "C:\\fixture\\private", "WTF/Account/fixture", "SavedVariables/fixture"):
            self.fixture.put("CraftArmy_GuideProbe/Core.lua", "-- " + sample + "\n")
            result = self.reject("C07", "CraftArmy_GuideProbe/Core.lua")
            self.assertNotIn(sample, str(result))

    def test_report_provenance_is_independent_and_unique(self):
        name = "CraftArmy_GuideProbe/Capture.lua"
        original = self.fixture.files[name]
        for data in ("-- missing\n", original.replace(b"0.1.2-dev", b"9.9-dev"), original + original):
            self.fixture.put(name, data)
            self.reject("C08", name)
        toc = "CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc"
        self.fixture.put(toc, self.fixture.files[toc].replace(b"0.1.2-dev", b"9.9-dev"))
        self.fixture.put(name, original.replace(b"0.1.2-dev", b"9.9-dev"))
        self.reject("C03", toc)
        self.reject("C08", name)

    def test_production_isolation_covers_additional_visible_tocs(self):
        for token in ("CraftArmy_GuideProbe", "craftarmy_diagnostics"):
            name = "CraftArmy_Extra/Extra.toc"
            self.fixture.put(name, "## Notes: " + token + "\n")
            self.reject("C09", name)

    def test_development_inventory_and_all_forbidden_tokens(self):
        self.fixture.put("CraftArmy_GuideProbe/Extra.lua", "-- extra\n")
        self.reject("C10", "CraftArmy_GuideProbe")
        (self.fixture.root / "CraftArmy_GuideProbe/Extra.lua").unlink()
        self.fixture.files.pop("CraftArmy_GuideProbe/Extra.lua")
        name = "CraftArmy_GuideProbe/Core.lua"
        for token in ("CraftArmyDB", "CraftArmyDiagnosticsDB", "loadfile", "dofile", "require", "loadstring", "io.open", "os.execute"):
            self.fixture.put(name, "local forbidden = " + token + "\n")
            self.reject("C10", name)

    def test_each_operational_warning(self):
        name = "docs/guides/guide-probe-validation.md"
        original = self.fixture.files[name]
        for token in (b"DEVELOPMENT ONLY", b"excluded from production release archives", b"No release archive", b"UNVERIFIED", b"installation", b"native"):
            self.fixture.put(name, original.replace(token, b"missing"))
            self.reject("C11", name)

    def test_symlink_file_parent_directory_and_nonregular_no_reads(self):
        name = "CraftArmy_GuideProbe/Capture.lua"
        path = self.fixture.root / name
        path.unlink()
        secret = self.fixture.root / "payload"
        secret.write_text("NEVER_READ_PAYLOAD")
        path.symlink_to(secret)
        original_stream = CHECK.POLICY.input_stream
        reads = []
        def guarded(p):
            reads.append(str(p))
            self.assertNotEqual(p, secret)
            self.assertNotEqual(p, path)
            return original_stream(p)
        with patch.object(CHECK.POLICY, "input_stream", guarded):
            result = self.reject("C01", name)
        self.assertNotIn("NEVER_READ_PAYLOAD", str(result))
        path.unlink()
        path.mkdir()
        self.reject("C01", name)
        path.rmdir()
        path.write_bytes(self.fixture.files[name])
        folder = self.fixture.root / "CraftArmy_GuideProbe"
        real = self.fixture.root / "moved"
        folder.rename(real)
        folder.symlink_to(real, target_is_directory=True)
        self.reject("C01")
        self.reject("C10", "CraftArmy_GuideProbe")

    def test_read_failure_is_safe_failure(self):
        original = CHECK.POLICY.input_stream
        def refused(path):
            if path == self.fixture.root / "CraftArmy_GuideProbe/Core.lua":
                raise PermissionError("PRIVATE_PAYLOAD/absolute/path")
            return original(path)
        with patch.object(CHECK.POLICY, "input_stream", refused):
            result = self.reject("C07")
        self.assertNotIn("PRIVATE_PAYLOAD", str(result))

    def test_all_allowlisted_sources_are_required_and_scanned(self):
        for name in DOCUMENTS:
            original = self.fixture.files[name]
            self.fixture.put(name, original + b"[bad](#missing-anchor)\n")
            self.reject("C12", name)
            self.fixture.put(name, original)
        name = "docs/testing.md"
        (self.fixture.root / name).unlink()
        self.reject("C12", name)

    def test_valid_links_anchors_percent_encoding_duplicate_headings_html_and_code(self):
        self.fixture.put("README.md", "# Same\n# Same\n<a id='explicit'></a>\n<a name=\"legacy\"></a>\n"
                         "[one](#same) [two](#same-1) [html](#explicit) [legacy](#legacy)\n"
                         "[cross](docs/test%69ng.md#test%20heading)\n"
                         "`[not link](#bad)`\n```md\n[not link](#bad)\n# Not heading\n```\n")
        self.fixture.put("docs/testing.md", "<a id='test heading'></a>\n# Real\n[back](../README.md#same-1)\n")
        result = self.fixture.result()
        self.assertEqual(result["findings"], [])
        self.assertEqual(result["links"], 6)
        self.assertNotIn("not-heading", CHECK.anchors("```\n# Not heading\n```"))

    def test_literal_inline_calls_are_not_links_but_real_missing_link_still_fails(self):
        literal = ("# Literal examples\n`callbacks[key](receiver,...)`\n"
                   "``callbacks[key](receiver, ...)``\n")
        self.fixture.put("README.md", literal)
        result = self.fixture.result()
        self.assertEqual(result["findings"], [])
        self.assertEqual(result["links"], 0)
        self.assertEqual(result["unverified"], [])
        self.fixture.put("README.md", literal + "[real link](missing-target.md)\n")
        result = self.reject("C12", "README.md")
        self.assertEqual(result["links"], 1)
        self.assertEqual(len(result["findings"]), 1)
        self.assertIn("missing-target.md", result["findings"][0]["message"])
        self.assertNotIn("receiver", str(result["findings"]))
        self.assertEqual(result["unverified"], [])

    def test_link_missing_anchor_target_and_invalid_current_target(self):
        self.fixture.put("README.md", "# Readme\n[bad](docs/testing.md#missing)\n")
        self.reject("C12", "README.md")
        (self.fixture.root / "docs/testing.md").unlink()
        self.reject("C12", "README.md")
        self.fixture.put("docs/testing.md", b"\xff\n")
        self.reject("C12", "docs/testing.md")

    def test_root_directory_links_at_all_source_depths(self):
        for source, target in (("README.md", "."), ("tools/README.md", ".."),
                               ("docs/dashboard/schema.md", "../..")):
            with self.subTest(source=source, target=target):
                original = self.fixture.files[source]
                self.fixture.put(source, "# Root link\n[root](" + target + ")\n")
                try:
                    result = self.fixture.result()
                    self.assertEqual(result["findings"], [], "R1 valid contained root directory")
                    self.assertEqual(result["links"], 1)
                    self.assertEqual(result["unverified"], [])
                finally:
                    self.fixture.put(source, original)

    def test_root_directory_fragment_is_unverified_without_content_or_ignore_query(self):
        self.fixture.put("tools/README.md", "# Root fragment\n[root](..#not-a-markdown-anchor)\n")
        original = CHECK.POLICY.input_stream
        def guarded(path):
            self.assertNotEqual(path, self.fixture.root, "root directory content must not be opened")
            return original(path)
        def no_ignore(name):
            self.fail("known root must not enter Git ignore classification: " + repr(name))
        with patch.object(CHECK.POLICY, "input_stream", guarded):
            result = CHECK.check(_root=self.fixture.root, _visible=self.fixture.files, _ignored=no_ignore)
        self.assertEqual(result["findings"], [], "R1 root fragment keeps explicit unverified semantics")
        self.assertEqual(result["links"], 1)
        self.assertEqual(len(result["unverified"]), 1)
        self.assertIn("non-Markdown fragment unverified", result["unverified"][0]["reason"])
        self.assertEqual(result["unverified"][0]["target"], ".")

    def test_root_boundary_missing_file_and_symlink_routes_remain_rejected(self):
        for source, target in (("README.md", ".."), ("tools/README.md", "../.."),
                               ("docs/dashboard/schema.md", "../../..")):
            original = self.fixture.files[source]
            self.fixture.put(source, "[escape](" + target + ")\n")
            self.reject("C12", source)
            self.fixture.put(source, original)
        for target in ("missing/..", "PLAN.md/.."):
            self.fixture.put("README.md", "[invalid route](" + target + ")\n")
            self.reject("C12", "README.md")
        alias = self.fixture.root / "alias"
        alias.symlink_to(self.fixture.root / "tools", target_is_directory=True)
        self.fixture.put("README.md", "[symlink route](alias/..)\n")
        self.reject("C12", "README.md")
        alias.unlink()
        file_alias = self.fixture.root / "linked.md"
        file_alias.symlink_to(self.fixture.root / "PLAN.md")
        visible = set(self.fixture.files) | {"linked.md"}
        self.fixture.put("README.md", "[symlink file](linked.md)\n")
        result = self.fixture.result(visible)
        self.assertTrue(any(f["code"] == "C12" and f["path"] == "README.md" for f in result["findings"]))
        type(self).variants += 1

    def test_link_traversal_symlinks_and_nonregular_targets(self):
        for target in ("../outside.md", "%2e%2e/outside.md", "/outside.md", "docs\\outside.md", "docs/%00file"):
            self.fixture.put("README.md", "[bad](" + target + ")\n")
            self.reject("C12", "README.md")
        name = "docs/testing.md"
        path = self.fixture.root / name
        path.unlink()
        path.symlink_to(self.fixture.root / "PLAN.md")
        self.fixture.put("README.md", "[bad](docs/testing.md#fixture)\n")
        self.reject("C12", "README.md")
        path.unlink()
        path.mkdir()
        self.reject("C12", name)

    def test_excluded_and_unscoped_targets_are_not_content_read_or_certified(self):
        self.fixture.put("README.md", "# Readme\n"
                         "[external](https://example.invalid/no-fetch)\n[private](.env#secret)\n"
                         "[artifact](artifacts/private.md#secret)\n[ignored](ignored.md#secret)\n"
                         "[history](docs/dashboard/evidence.md#secret)\n"
                         "[unknown](new.md#secret)\n[nonmd](image.bin#secret)\n")
        for name in (".env", "artifacts/private.md", "ignored.md", "docs/dashboard/evidence.md", "new.md", "image.bin"):
            self.fixture.put(name, "NEVER_READ_SECRET\n")
        visible = set(self.fixture.files) - {"ignored.md"}
        original = CHECK.POLICY.input_stream
        def guarded(path):
            self.assertNotEqual(path.name, ".env")
            self.assertNotIn(path.name, ("private.md", "ignored.md", "evidence.md", "new.md", "image.bin"))
            return original(path)
        with patch.object(CHECK.POLICY, "input_stream", guarded):
            result = self.fixture.result(visible, ignored={"ignored.md"})
        self.assertEqual(result["findings"], [])
        self.assertEqual(len(result["unverified"]), 7)
        self.assertNotIn("NEVER_READ_SECRET", str(result))
        self.assertEqual(result["documents"], 11)

    def test_missing_nonallowlisted_link_is_failure_not_ignored_success(self):
        self.fixture.put("README.md", "[bad](missing-current.md#heading)\n")
        result = self.reject("C12", "README.md")
        self.assertIn("missing-current.md", str(result["findings"]))
        self.assertEqual(result["unverified"], [])

    def test_ignore_query_is_read_only_fixed_and_distinguishes_failure(self):
        class Reply:
            returncode = 1
        with patch.object(CHECK.POLICY.System, "which", return_value="/usr/bin/git"):
            with patch.object(CHECK.POLICY.subprocess, "run", return_value=Reply()) as run:
                self.assertFalse(CHECK.POLICY.ignored_input(self.fixture.root, "missing.md"))
                argv = run.call_args.args[0]
                self.assertEqual(argv, ["/usr/bin/git", "check-ignore", "--no-index", "-q", "--", "missing.md"])
                self.assertFalse(run.call_args.kwargs["shell"])
                Reply.returncode = 0
                self.assertTrue(CHECK.POLICY.ignored_input(self.fixture.root, "ignored.md"))
                Reply.returncode = 128
                with self.assertRaises(CHECK.POLICY.Blocked):
                    CHECK.POLICY.ignored_input(self.fixture.root, "bad.md")

    def test_unsafe_or_missing_allowlisted_input_cannot_become_unverified(self):
        visible = set(self.fixture.files) - {"docs/testing.md"}
        self.fixture.put("README.md", "[bad](docs/testing.md#fixture)\n")
        result = self.fixture.result(visible)
        self.assertTrue(any(f["path"] == "docs/testing.md" for f in result["findings"]))
        type(self).variants += 1

    def test_historical_bodies_are_not_imported_read_or_hashed(self):
        names = {"tools/check_dashboard.py", "tools/check_guide_probe.py", "tests/interface_metadata.py",
                 "docs/dashboard/evidence.md", "docs/compatibility/interface-120107.md"}
        for name in names:
            self.fixture.put(name, b"raise RuntimeError('DO_NOT_EXECUTE')\xff")
        original = CHECK.POLICY.input_stream
        def guarded(path):
            self.assertNotIn(path.relative_to(self.fixture.root).as_posix(), names)
            return original(path)
        with patch.object(CHECK.POLICY, "input_stream", guarded):
            self.assertEqual(self.fixture.result()["findings"], [])

    def test_comment_drift_is_not_whole_toc_hash_acceptance(self):
        for folder in ("CraftArmy", "CraftArmy_Diagnostics"):
            name = folder + "/" + folder + ".toc"
            self.fixture.put(name, self.fixture.files[name] + b"# harmless comment\n")
        self.assertEqual(self.fixture.result()["findings"], [])
        name = "CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc"
        self.fixture.put(name, self.fixture.files[name] + b"# extra parsed entry\n")
        self.reject("C04", name)

    def test_visibility_uses_only_fixed_name_inventory_and_fails_closed(self):
        calls = []
        class Names:
            def git(inner, root, *args):
                calls.append(args)
                return b"README.md\0ignored/private.md\0"
        self.assertEqual(CHECK.POLICY.visible_inputs(self.fixture.root, _system=Names()), {"README.md", "ignored/private.md"})
        self.assertEqual(calls, [("ls-files", "-z", "--cached", "--others", "--exclude-standard")])
        class Bad:
            def git(inner, root, *args):
                return b"unterminated"
        result = CHECK.check(_root=self.fixture.root, _system=Bad())
        self.assertEqual(result["findings"][0]["code"], "INPUT")
        class Unavailable:
            def git(inner, root, *args):
                raise CHECK.POLICY.Blocked("PRIVATE_PAYLOAD")
        result = CHECK.check(_root=self.fixture.root, _system=Unavailable())
        self.assertEqual(result["documents"], 0)
        self.assertNotIn("PRIVATE_PAYLOAD", str(result))

    def test_cli_is_opt_in_fixed_root_and_preserves_failure_status(self):
        with patch.object(CHECK, "check", side_effect=AssertionError("must not execute")):
            with redirect_stderr(io.StringIO()):
                for argv in (["--root", "/other"], ["--help"], ["--command", "echo"]):
                    self.assertEqual(CHECK.main(argv), 2)
        with patch.object(CHECK, "check", return_value=self.fixture.result()):
            with redirect_stdout(io.StringIO()):
                self.assertEqual(CHECK.main([]), 0)
        self.fixture.put("CraftArmy/Core.lua", "local bad = OtherDB\n")
        with patch.object(CHECK, "check", return_value=self.fixture.result()):
            out, err = io.StringIO(), io.StringIO()
            with redirect_stdout(out), redirect_stderr(err):
                self.assertEqual(CHECK.main([]), 1)
            self.assertIn("FAIL C06", err.getvalue())
            self.assertNotIn("PASS", err.getvalue())

    def test_document_links_and_status_formatting_are_advisory_not_implementation_gates(self):
        self.fixture.put("README.md", "# Readme\n[missing](absent.md)\n")
        self.fixture.put("TASKS.md", "# Current state  \n\n")
        result = self.fixture.result()
        self.assertTrue(result["findings"])
        self.assertTrue(all(f["severity"] == "warning" for f in result["findings"]))
        with patch.object(CHECK, "check", return_value=result), \
                redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()) as err:
            self.assertEqual(CHECK.main([]), 0)
        self.assertIn("WARN C12", err.getvalue())
        self.assertIn("WARN C07", err.getvalue())

    def test_operational_safety_document_defects_remain_blocking(self):
        name = "docs/guides/guide-probe-validation.md"
        self.fixture.put(name, "# Guide\n")
        result = self.fixture.result()
        self.assertTrue(any(f["code"] == "C11" and f["severity"] == "error" for f in result["findings"]))
        with patch.object(CHECK, "check", return_value=result), \
                redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()):
            self.assertEqual(CHECK.main([]), 1)

    def test_unreadable_safety_guide_cannot_bypass_operational_checks_via_cache(self):
        name = "docs/guides/guide-probe-validation.md"
        for value in (b"\xff\n", b"# Guide\n\xff"):
            self.fixture.put(name, value)
            result = self.fixture.result()
            self.assertTrue(any(f["code"] == "C11" and f["severity"] == "error"
                                for f in result["findings"]), result)
            with patch.object(CHECK, "check", return_value=result), \
                    redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()):
                self.assertEqual(CHECK.main([]), 1)


if __name__ == "__main__":
    suite = unittest.defaultTestLoader.loadTestsFromTestCase(CurrentStructureTests)
    result = unittest.TextTestRunner(verbosity=2).run(suite)
    print(f"{CurrentStructureTests.variants} attributable negative fixture outcomes; no addon/native/historical execution")
    raise SystemExit(not result.wasSuccessful())
