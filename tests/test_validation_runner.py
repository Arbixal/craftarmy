#!/usr/bin/env python3
"""Isolated stdlib regressions; never execute the real validation batch."""
from contextlib import redirect_stderr, redirect_stdout
import copy
import hashlib
import importlib.util
import io
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time
import unittest
from unittest import mock

SCRIPT = Path(__file__).resolve().parents[1] / "tools/run_validation.py"
NATIVE_REPLACEMENTS = [
    "integration.native_movement", "integration.native_scheduling", "integration.native_qualification",
    "integration.native_surfaces", "integration.native_lifecycle", "integration.native_containment",
    "integration.native_tool_letters", "integration.native_collection", "integration.native_publication",
    "integration.native_repair", "integration.native_input",
]


def load_runner():
    spec = importlib.util.spec_from_file_location("validation_runner", SCRIPT)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


class FakeSystem:
    """Mixin with mock read-only Git, but REAL filesystem, reports and child probes."""
    def setup(self, runner, root):
        self.runner, self.root = runner, root
        self.names = ["source.txt", "untracked.txt", "deleted.txt", "tools/run_validation.py"]
        self.head, self.status = b"fixture-head\n", b"?? untracked.txt\0"
        self.missing, self.ignore_error = set(), False
        self.git_calls, self.reports, self.children = [], [], []
        self.snapshot_count = 0
        self.on_snapshot = None
        self.error = None
        self.interrupt = False
        self.fixed_id = None

    def which(self, name):
        return None if name in self.missing else super().which(name)

    def git(self, root, *args):
        self.git_calls.append(args)
        if args == ("rev-parse", "--show-toplevel"):
            return os.fsencode(root) + b"\n"
        if args[0] == "check-ignore":
            if self.ignore_error:
                raise self.runner.Blocked("output is not ignored")
            return b""
        if args[0] == "ls-files":
            return b"".join(os.fsencode(n) + b"\0" for n in self.names)
        if args == ("rev-parse", "--git-path", "index"):
            return b"fixture-index\n"
        if args == ("rev-parse", "HEAD"):
            return self.head
        if args[0] == "status":
            return self.status
        raise AssertionError("unexpected Git operation: " + repr(args))

    def snapshot(self, root):
        self.snapshot_count += 1
        if self.on_snapshot:
            self.on_snapshot(self.snapshot_count)
        if self.error == "snapshot":
            raise OSError("fixture snapshot failure")
        return super().snapshot(root)

    def write_report(self, directory, value):
        if self.error == "report":
            raise OSError("fixture report failure")
        super().write_report(directory, value)
        saved = json.loads((directory / "results.json").read_text())
        assert saved == value
        assert not list(directory.glob(".results-*.tmp"))
        self.reports.append(copy.deepcopy(saved))

    def open_log(self, path):
        if self.error == "log":
            raise OSError("fixture log failure")
        return super().open_log(path)

    def popen(self, argv, **kwargs):
        if self.error == "spawn":
            raise OSError("fixture spawn failure")
        assert kwargs["shell"] is False
        assert kwargs["cwd"] == self.root
        assert kwargs["env"]["GIT_OPTIONAL_LOCKS"] == "0"
        child = super().popen(argv, **kwargs)
        self.children.append(child)
        if self.interrupt:
            original_wait = child.wait
            def interrupt_once(*args, **kw):
                child.wait = original_wait
                deadline = time.monotonic() + 5
                while not (self.root / "ready").exists():
                    if time.monotonic() > deadline:
                        raise AssertionError("controlled child did not become ready")
                    time.sleep(0.01)
                raise KeyboardInterrupt
            child.wait = interrupt_once
        return child

    def run_id(self):
        return self.fixed_id or super().run_id()


class PlanningTests(unittest.TestCase):
    def test_default_plan(self):
        result = subprocess.run([sys.executable, "-B", str(SCRIPT)],
                                capture_output=True, check=False)
        self.assertEqual(result.returncode, 0, result.stderr)
        plan = json.loads(result.stdout)
        self.assertEqual(plan["status"], "PLAN_ONLY")
        self.assertEqual(plan["profile"], "full")
        self.assertEqual(plan["schema_version"], 4)
        self.assertEqual(plan["discovered"], 69)  # 63 normal, 3 extended and 3 historical.
        self.assertEqual(plan["normal_discovered"], 63)
        self.assertEqual(plan["execution_status"], "READY")
        self.assertFalse(any(c["blocked_reason"] for c in plan["commands"]))
        self.assertEqual(len(plan["historical_snapshots"]), 3)

    def test_plan_and_help_have_no_side_effects(self):
        runner = load_runner()
        with mock.patch.object(runner, "execute", side_effect=AssertionError("execution")), \
                mock.patch.object(runner.subprocess, "run", side_effect=AssertionError("child")), \
                mock.patch.object(runner.subprocess, "Popen", side_effect=AssertionError("child")), \
                mock.patch.object(runner.Path, "mkdir", side_effect=AssertionError("mkdir")), \
                mock.patch.object(runner.Path, "open", side_effect=AssertionError("open")):
            with redirect_stdout(io.StringIO()):
                self.assertEqual(runner.main([]), 0)
                with self.assertRaises(SystemExit) as caught:
                    runner.main(["--help"])
                self.assertEqual(caught.exception.code, 0)
        with tempfile.TemporaryDirectory(prefix="a05-plan-", dir=temp_base()) as temp:
            for args in ([], ["--help"]):
                result = subprocess.run([sys.executable, "-B", str(SCRIPT), *args],
                                        cwd=temp, capture_output=True)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual(list(Path(temp).iterdir()), [])

    def test_exact_full_manifest(self):
        runner = load_runner()
        plan = runner.plan(SCRIPT.parent.parent)
        legacy = [c["requested_argv"] for c in plan["commands"] if c["kind"] == "legacy_integration"]
        paths = sorted(str(p.relative_to(SCRIPT.parent.parent)) for p in
                       (SCRIPT.parent.parent / "tests").glob("*.lua") if p.name != "run_profile.lua")
        self.assertEqual(legacy, [["lua5.1", p] for p in paths])
        self.assertEqual(len(legacy), 13)  # Reviewed Cooking/startup/L/S/native owners retired.
        self.assertNotIn(["lua5.1", "tests/cooking_enchant.lua"], legacy)
        self.assertNotIn(["lua5.1", "tests/startup_recovery.lua"], legacy)
        self.assertNotIn(["lua5.1", "tests/legacy_ready_scroll.lua"], legacy)
        argv = [c["requested_argv"] for c in plan["commands"]]
        for path in ("tests/test_validation_runner.py", "tests/test_current_structure.py",
                     "tools/check_current_structure.py", "tools/check_diagnostics.py"):
            self.assertIn(["python3", "-B", path], argv)
        for path in runner.HISTORICAL_BLOCKERS:
            self.assertNotIn(["python3", "-B", path], argv)
        self.assertIn(["git", "diff", "--no-ext-diff", "--check"], argv)
        self.assertIn(["luacheck", "--config", ".luacheckrc", *runner.LUA_ROOTS], argv)
        self.assertIn(["stylua", "--check", "--config-path", ".stylua.toml", *runner.LUA_ROOTS], argv)
        parses = [c for c in plan["commands"] if c["id"].startswith("parse:")]
        # L01-L04 retain all four normal hosts; the retired legacy owner is no longer parsed.
        # Extended hosts are still parsed, never run by full.
        self.assertEqual(len(parses), 107)
        self.assertNotIn("parse:tests/native_viewport.lua", [c["id"] for c in parses])
        self.assertNotIn("parse:tests/scroll_performance.lua", [c["id"] for c in parses])
        self.assertNotIn("parse:tests/cooking_enchant.lua", [c["id"] for c in parses])
        self.assertNotIn("parse:tests/startup_recovery.lua", [c["id"] for c in parses])
        self.assertNotIn("parse:tests/legacy_ready_scroll.lua", [c["id"] for c in parses])
        self.assertEqual([c["path"] for c in plan["commands"] if c["kind"] == "host"],
                           ["tests/integration/test_cooking_enchant.lua",
                              "tests/integration/test_core_oversized.lua", "tests/integration/test_core_validation.lua",
                                 "tests/integration/test_dashboard_cleanup.lua",
                                "tests/integration/test_dashboard_native_ui.lua",
                                "tests/integration/test_dashboard_redraw.lua",
                                 "tests/integration/test_dashboard_scroll_queue.lua",
                                 "tests/integration/test_embedded_native_seed.lua",
                                 "tests/integration/test_knowledge_lifecycle.lua",
                                 "tests/integration/test_knowledge_storage.lua",
                                "tests/integration/test_legacy_scroll_admission.lua",
                                "tests/integration/test_legacy_scroll_budgets.lua",
                                "tests/integration/test_legacy_scroll_ownership.lua",
                               "tests/integration/test_legacy_scroll_surfaces.lua",
                               "tests/integration/test_native_collection.lua",
                               "tests/integration/test_native_containment.lua",
                               "tests/integration/test_native_input.lua",
                               "tests/integration/test_native_lifecycle.lua",
                               "tests/integration/test_native_movement.lua",
                               "tests/integration/test_native_publication.lua",
                               "tests/integration/test_native_qualification.lua",
                               "tests/integration/test_native_repair.lua",
                               "tests/integration/test_native_scheduling.lua",
                               "tests/integration/test_native_surfaces.lua",
                               "tests/integration/test_native_tool_letters.lua",
                             "tests/integration/test_ready_scrolling.lua",
                                  "tests/integration/test_scroll_budgets.lua",
                                  "tests/integration/test_scroll_handoff.lua",
                                  "tests/integration/test_scroll_ownership.lua",
                                 "tests/integration/test_scroll_revocation.lua",
                                "tests/integration/test_scroll_surfaces.lua",
                              "tests/integration/test_startup_recovery.lua",
                               "tests/integration/test_storage_batch.lua",
                              "tests/integration/test_storage_migration.lua",
                              "tests/integration/test_storage_ownership.lua",
                              "tests/integration/test_storage_reentry.lua",
                             "tests/integration/test_viewport_fixtures.lua",
                             "tests/integration/test_viewport_runtime.lua", "tests/unit/test_core_oversized.lua",
                              "tests/unit/test_core_validation.lua",
                              "tests/unit/test_frame_batch.lua",
                              "tests/unit/test_item_enchants.lua",
                              "tests/unit/test_knowledge_native.lua",
                             "tests/unit/test_model_counts_lifetime.lua",
                           "tests/unit/test_profession_capabilities.lua", "tests/unit/test_startup_recovery.lua"])
        self.assertEqual(len(set(c["id"] for c in plan["commands"])), len(plan["commands"]))

    def test_invalid_cli_never_executes(self):
        runner = load_runner()
        bad = (["--execute"], ["--actor", "primary"], ["--execute", "--actor", "independent"],
               ["--root", "/"], ["--output", "/"], ["--command", "true"], ["--skip", "runner"],
               ["--keep-going"], ["--retry"], ["--manifest", "x"], ["--filter", "runner"],
               ["--exec", "--actor", "user"], ["--execute", "--act", "user"])
        with mock.patch.object(runner, "execute", side_effect=AssertionError("executed")), \
                redirect_stderr(io.StringIO()):
            for args in bad:
                with self.subTest(args=args), self.assertRaises(SystemExit) as caught:
                    runner.main(args)
                self.assertEqual(caught.exception.code, 2)

    def test_cli_actor_is_declared_only(self):
        runner = load_runner()
        for actor in runner.ACTORS:
            with mock.patch.object(runner, "execute", return_value=19) as execute, redirect_stdout(io.StringIO()):
                self.assertEqual(runner.main(["--profile", "full", "--execute", "--actor", actor]), 19)
                self.assertEqual(execute.call_args.args, (SCRIPT.resolve().parent.parent, actor))
                self.assertEqual(execute.call_args.kwargs["_plan"]["execution_status"], "READY")

    def test_cli_displays_exact_selection_reasons_before_execute_or_any_child(self):
        runner = load_runner()
        selected = {"status": "PLAN_ONLY", "profile": "affected", "execution_status": "READY",
                    "commands": [{"id": "fixture", "requested_argv": ["python3", "fixture.py"],
                                  "reasons": ["changed -> owner -> consumer"]}]}
        output = io.StringIO()
        def execute(root, actor, **kwargs):
            self.assertEqual(json.loads(output.getvalue()), selected)
            self.assertEqual(kwargs["_plan"], selected)
            self.assertLessEqual(kwargs["_gate_started"], time.monotonic())
            self.assertEqual(actor, "implementer")
            return 17
        with mock.patch.object(runner, "plan", return_value=selected), \
                mock.patch.object(runner, "execute", side_effect=execute), \
                mock.patch.object(runner.subprocess, "Popen", side_effect=AssertionError("unexpected child")), \
                redirect_stdout(output):
            self.assertEqual(runner.main(["--profile", "affected", "--execute", "--actor", "implementer"]), 17)

    def test_instruction_only_cli_reports_no_checks_without_execution(self):
        runner = load_runner()
        selected = {"execution_status": "EMPTY", "commands": [],
                    "classifications": [{"path": "AGENTS.md", "classification": "instruction change"}]}
        with mock.patch.object(runner, "plan", return_value=selected), \
                mock.patch.object(runner, "execute", side_effect=AssertionError("unnecessary execution")), \
                redirect_stdout(io.StringIO()) as output:
            self.assertEqual(runner.main(["--profile", "affected", "--execute", "--actor", "user"]), 0)
        self.assertIn("NO CHECKS", output.getvalue())


def temp_base():
    preferred = Path("/tmp/opencode")
    return str(preferred) if preferred.is_dir() else None


class FixtureTests(unittest.TestCase):
    def setUp(self):
        self.runner = load_runner()
        self.temp = tempfile.TemporaryDirectory(prefix="a05-fixture-", dir=temp_base())
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root / "tools").mkdir()
        (self.root / "tools/run_validation.py").write_bytes(SCRIPT.read_bytes())
        (self.root / "source.txt").write_bytes(b"observed source\n")
        (self.root / "untracked.txt").write_bytes(b"untracked input\n")
        (self.root / "fixture-index").write_bytes(b"fake index bytes")
        cls = type("FixtureSystem", (FakeSystem, self.runner.System), {})
        self.system = cls()
        self.system.setup(self.runner, self.root)
        # unittest cleanups are LIFO: reap probes before removing their temporary cwd.
        self.addCleanup(self.cleanup_children)

    def cleanup_children(self):
        for child in self.system.children:
            if child.poll() is None:
                self.runner.stop_child(child)
            else:
                # Never signal an exited/reaped child's potentially reused PID/group.
                child.wait()

    def manifest(self, *probes):
        return tuple(("probe_" + str(i), (sys.executable, "-B", "-c", source))
                     for i, source in enumerate(probes))

    def run_fixtures(self, manifest=None):
        manifest = manifest or self.manifest("print('first')", "print('second')")
        with redirect_stdout(io.StringIO()) as out, redirect_stderr(io.StringIO()) as err:
            code = self.runner.execute(self.root, "implementer", _manifest=manifest, _system=self.system)
        self.output, self.error_output = out.getvalue(), err.getvalue()
        return code

    def report(self):
        profile = self.system.reports[-1].get("selection", {}).get("profile", "fixture")
        directory = self.root / ("artifacts/validation/latest-" + profile)
        return json.loads((directory / "results.json").read_text()), directory

    def test_serial_success_full_streams_argv_identity_atomic_reports(self):
        probes = self.manifest(
            "import pathlib,sys; assert not pathlib.Path('order').exists(); "
             "pathlib.Path('order').write_text('1'); sys.stdout.buffer.write(b'x'*2100123); "
             "sys.stderr.buffer.write(b'y'*1100321)",
             "import pathlib; assert pathlib.Path('order').read_text()=='1'; print('second')")
        # UTC report wiring is independent of host wall-clock adjustments.
        timestamps = tuple("2026-12-14T05:19:32.%06d+00:00" % i for i in range(7))
        original_utc = self.runner.utc
        with mock.patch.object(self.runner, "utc", side_effect=timestamps) as controlled_utc:
            self.assertEqual(self.run_fixtures(probes), 0)
            self.assertEqual(controlled_utc.call_count, len(timestamps))
        self.assertIs(self.runner.utc, original_utc)
        report, directory = self.report()
        self.assertEqual(report["started_at"], timestamps[0])
        self.assertEqual(report["ended_at"], timestamps[6])
        self.assertEqual(report["status"], "PASS")
        self.assertEqual(report["schema_version"], 2)
        self.assertIn("DECLARED_ONLY", report["attribution"])
        self.assertEqual(report["actor"], "implementer")
        self.assertEqual(report["manifest"], self.runner.identity(probes))
        self.assertEqual(report["runner"]["sha256"], hashlib.sha256(SCRIPT.read_bytes()).hexdigest())
        self.assertEqual((directory / "probe_0.stdout.log").read_bytes(), b"x" * 2100123)
        self.assertEqual((directory / "probe_0.stderr.log").read_bytes(), b"y" * 1100321)
        self.assertNotIn("xxxxx", self.output)
        self.assertEqual(report["commands"][0]["requested_argv"], list(probes[0][1]))
        for index, item in enumerate(report["commands"]):
            self.assertTrue(Path(item["actual_argv"][0]).is_absolute())
            self.assertEqual(item["resolved_executable"], item["actual_argv"][0])
            self.assertEqual(item["cwd"], str(self.root))
            self.assertEqual(item["exit_code"], 0)
            self.assertGreaterEqual(item["duration_seconds"], 0)
            self.assertEqual(item["started_at"], timestamps[1 + 2 * index])
            self.assertEqual(item["ended_at"], timestamps[2 + 2 * index])
            self.assertLessEqual(item["started_at"], item["ended_at"])
        self.assertNotIn("input_before", report)
        self.assertNotIn("input_after", report)
        self.assertTrue(report["input_stable"])
        self.assertEqual(report["scope"]["head"], "fixture-head")
        self.assertEqual({p.name for p in directory.iterdir()},
                         {"results.json", "probe_0.stdout.log", "probe_0.stderr.log",
                          "probe_1.stdout.log", "probe_1.stderr.log"})
        states = [[e["status"] for e in r["commands"]] for r in self.system.reports]
        self.assertEqual(states[0], ["NOT_RUN", "NOT_RUN"])
        for state in (["RUNNING", "NOT_RUN"], ["PASS", "NOT_RUN"], ["PASS", "RUNNING"], ["PASS", "PASS"]):
            self.assertIn(state, states)
        self.assertEqual(self.system.reports[-1]["status"], "PASS")
        if os.name == "posix":
            self.assertEqual(directory.stat().st_mode & 0o777, 0o700)

    def test_logs_stream_before_child_exits(self):
        original = self.system.popen
        def observed(argv, **kwargs):
            child = original(argv, **kwargs)
            original_wait = child.wait
            def observe_wait(*args, **kw):
                child.wait = original_wait
                deadline = time.monotonic() + 5
                while not (self.root / "ready").exists():
                    if time.monotonic() > deadline:
                        child.kill()
                        child.wait()
                        raise AssertionError("child did not produce output")
                    time.sleep(0.01)
                self.assertIsNone(child.poll())
                self.assertEqual(os.fstat(kwargs["stdout"].fileno()).st_size, 1200007)
                self.assertEqual(os.fstat(kwargs["stderr"].fileno()).st_size, 1100009)
                (self.root / "release").touch()
                return original_wait(*args, **kw)
            child.wait = observe_wait
            return child
        self.system.popen = observed
        probe = ("import pathlib,sys,time; sys.stdout.buffer.write(b'x'*1200007); sys.stdout.flush(); "
                 "sys.stderr.buffer.write(b'y'*1100009); sys.stderr.flush(); pathlib.Path('ready').touch(); "
                 "exec('while not pathlib.Path(\"release\").exists(): time.sleep(0.01)')")
        self.assertEqual(self.run_fixtures(self.manifest(probe)), 0)

    def test_rejected_stream_assertion_reaps_before_temporary_removal(self):
        events = []

        class RejectingFixture(FixtureTests):
            def assertEqual(case, first, second, *args, **kwargs):
                if isinstance(second, int) and second == 1200007:
                    case.assertIsNone(case.system.children[0].poll())
                    case.assertFalse((case.root / "release").exists())
                    events.append("streaming assertion rejected with live unreleased child")
                    case.fail("deliberately rejected streaming assertion before release")
                return super().assertEqual(first, second, *args, **kwargs)

            def addCleanup(case, function, *args, **kwargs):
                if getattr(function, "__self__", None) is getattr(case, "temp", None):
                    def checked_temporary_removal():
                        case.assertTrue(case.root.exists())
                        case.assertEqual(len(case.system.children), 1)
                        child = case.system.children[0]
                        case.assertIsNotNone(child.returncode,
                                             "registered cleanup must terminate/reap before temporary removal")
                        if os.name == "posix":
                            with case.assertRaises(ChildProcessError):
                                os.waitpid(child.pid, os.WNOHANG)
                        events.append("child reaped before temporary removal")
                        function(*args, **kwargs)
                        events.append("temporary directory removed")
                    return super().addCleanup(checked_temporary_removal)
                return super().addCleanup(function, *args, **kwargs)

        case = RejectingFixture("test_logs_stream_before_child_exits")
        result = unittest.TestResult()
        try:
            with mock.patch.object(os, "killpg", wraps=getattr(os, "killpg", None), create=True) as killpg:
                case.run(result)
            self.assertEqual(len(result.errors), 0, result.errors)
            self.assertEqual(len(result.failures), 1, result.failures)
            self.assertIn("deliberately rejected streaming assertion before release", result.failures[0][1])
            self.assertEqual(events, ["streaming assertion rejected with live unreleased child",
                                      "child reaped before temporary removal", "temporary directory removed"])
            self.assertFalse(case.root.exists())
            if os.name == "posix":
                pid = case.system.children[0].pid
                self.assertEqual([call.args for call in killpg.call_args_list],
                                 [(pid, case.runner.signal.SIGTERM), (pid, case.runner.signal.SIGKILL)])
        finally:
            # The deliberate RED must be safe even before registered cleanup is fixed.
            emergency = False
            for child in getattr(getattr(case, "system", None), "children", []):
                if child.poll() is None:
                    case.runner.stop_child(child)
                    emergency = True
                else:
                    child.wait()
            if hasattr(case, "temp"):
                case.temp.cleanup()
            if emergency:
                print("cleanup regression emergency finally: terminated/reaped probe before temporary cleanup")

    def test_registered_cleanup_does_not_signal_already_exited_children(self):
        self.assertEqual(self.run_fixtures(self.manifest("pass")), 0)
        child = self.system.children[0]
        self.assertEqual(child.returncode, 0)
        with mock.patch.object(self.runner, "stop_child", side_effect=AssertionError("reused PID/group targeted")), \
                mock.patch.object(child, "wait", wraps=child.wait) as wait:
            self.cleanup_children()
            wait.assert_called_once_with()

    def test_nonzero_is_fail_fast_no_retry(self):
        self.assertEqual(self.run_fixtures(self.manifest("raise SystemExit(7)", "raise AssertionError('not run')")), 1)
        report, directory = self.report()
        self.assertEqual(report["status"], "FAIL")
        self.assertEqual(report["commands"][0]["exit_code"], 7)
        self.assertEqual(report["commands"][1]["status"], "NOT_RUN")
        self.assertIsNone(report["commands"][1]["stdout"])
        self.assertFalse((directory / "probe_1.stdout.log").exists())
        self.assertEqual(len(self.system.children), 1)

    def test_advisory_failure_is_visible_but_does_not_block_required_checks(self):
        manifest = self.manifest("raise SystemExit(2)", "print('required check')")
        selected = {"profile": "affected", "execution_status": "READY", "commands": [
            {"id": name, "requested_argv": list(argv), "reasons": ["fixture"],
             "layer": "static", "advisory": i == 0}
            for i, (name, argv) in enumerate(manifest)]}
        with mock.patch.object(self.runner, "plan", return_value=selected), redirect_stdout(io.StringIO()):
            self.assertEqual(self.runner.execute(self.root, "implementer", _plan=selected,
                                                _system=self.system), 0)
        report, _ = self.report()
        self.assertEqual(report["status"], "PASS")
        self.assertEqual([c["status"] for c in report["commands"]], ["WARN", "PASS"])
        self.assertIn("advisory check failed", report["reasons"][0])

    def test_current_checker_failure_stays_visible_and_historical_context_is_not_a_command(self):
        path = "tools/check_current_structure.py"
        (self.root / path).write_text("raise SystemExit(4)\n")
        self.system.names.append(path)
        selected = {"schema_version": 4, "profile": "affected", "execution_status": "READY", "hints": [],
                    "historical_snapshots": [{"path": "tools/check_dashboard.py", "kind": "historical_snapshot",
                        "executed": False, "execution_status": "PROHIBITED", "reason": "frozen context only"}],
                    "commands": [{"id": "current", "requested_argv": [sys.executable, "-B", path],
                        "reasons": ["current structural dependency"], "layer": "static"},
                        {"id": "later", "requested_argv": [sys.executable, "-B", "-c", "pass"],
                         "reasons": ["pending"], "layer": "integration"}]}
        with mock.patch.object(self.runner, "plan", return_value=selected), redirect_stdout(io.StringIO()):
            self.assertEqual(self.runner.execute(self.root, "implementer", _plan=selected, _system=self.system), 1)
        report, _ = self.report()
        self.assertEqual(report["selection"], selected)
        self.assertEqual(report["selection"]["schema_version"], 4)
        self.assertEqual(report["status"], "FAIL")
        self.assertEqual(report["commands"][0]["exit_code"], 4)
        self.assertEqual(report["commands"][1]["status"], "NOT_RUN")
        self.assertEqual(len(report["commands"]), 2)
        self.assertFalse(report["selection"]["historical_snapshots"][0]["executed"])

    def test_selected_reporting_progress_durations_reasons_and_plan_drift(self):
        manifest = self.manifest("pass")
        selected = {"profile": "affected", "execution_status": "READY", "hints": [], "commands": [
            {"id": manifest[0][0], "requested_argv": list(manifest[0][1]),
             "reasons": ["changed -> owner -> consumer"], "layer": "unit"}]}
        with mock.patch.object(self.runner, "plan", return_value=selected), \
                redirect_stdout(io.StringIO()) as output:
            self.assertEqual(self.runner.execute(self.root, "implementer", _plan=selected, _system=self.system), 0)
        report, _ = self.report()
        self.assertEqual(report["selection"], selected)
        self.assertEqual(report["commands"][0]["selection_reasons"], ["changed -> owner -> consumer"])
        self.assertIn("CHECK 1/1 START", output.getvalue())
        self.assertIn("CHECK 1/1 PASS", output.getvalue())
        self.assertIn("SLOW CHECKS", output.getvalue())
        self.assertEqual(report["slow_checks"][0]["id"], manifest[0][0])
        self.assertGreaterEqual(report["timing"]["unit_seconds"], 0)
        children = len(self.system.children)
        changed = copy.deepcopy(selected)
        changed["hints"] = ["unmapped-new-code.lua"]
        with mock.patch.object(self.runner, "plan", return_value=changed), redirect_stdout(io.StringIO()):
            self.assertEqual(self.runner.execute(self.root, "implementer", _plan=selected, _system=self.system), 2)
        self.assertEqual(len(self.system.children), children)
        self.assertIn("selection/input changed", self.system.reports[-1]["reasons"][0])

    def test_complete_gate_clock_includes_snapshots_reports_and_pre_execute_time_not_child_sum(self):
        clock = [10.0]
        original = self.system.write_report
        def report_time(directory, value):
            original(directory, value)
            clock[0] += 50.0  # Controlled bookkeeping delay; not a benchmark/sleep.
        self.system.write_report = report_time
        self.system.on_snapshot = lambda _: clock.__setitem__(0, clock[0] + 100.0)
        manifest = self.manifest("pass")
        selected = {"profile": "full", "execution_status": "READY", "hints": [], "commands": [
            {"id": manifest[0][0], "requested_argv": list(manifest[0][1]), "reasons": ["profile:full"], "layer": "unit"}]}
        with mock.patch.object(self.runner.time, "monotonic", side_effect=lambda: clock[0]), \
                mock.patch.object(self.runner, "plan", return_value=selected), redirect_stdout(io.StringIO()) as output:
            self.assertEqual(self.runner.execute(self.root, "implementer", _plan=selected,
                                                _system=self.system, _gate_started=0.0), 0)
        report, _ = self.report()
        timing = report["timing"]
        self.assertEqual(timing["child_seconds"], 0)
        self.assertEqual(timing["unit_seconds"], 0)
        self.assertGreater(timing["gate_seconds"], 300)
        self.assertEqual(timing["bookkeeping_seconds"], timing["gate_seconds"])
        self.assertEqual(timing["target_basis"], "gate_seconds")
        self.assertTrue(timing["target_overrun"])
        self.assertIn("TARGET OVERRUN", output.getvalue())
        self.assertEqual(self.system.reports[-2]["status"], "FINALIZING")
        self.assertIsNone(self.system.reports[-2]["timing"]["gate_seconds"])
        self.assertEqual(self.system.reports[-1]["status"], "PASS")

    def test_protection_comparison_detects_unowned_new_deleted_bytes_and_metadata(self):
        before = self.system.snapshot(self.root)
        after = copy.deepcopy(before)
        after["files"][0]["sha256"] = "changed"
        path = after["files"][0]["path"]
        proof = self.runner.compare_protection(before, after, [path])
        self.assertEqual(proof["changed"], [path])
        for mutate in (lambda b: b["files"].pop(),
                       lambda b: b["files"].append({"path": "new.lua", "state": "REGULAR", "sha256": "new"}),
                       lambda b: b["files"][0].update(sha256="changed"),
                       lambda b: b.update(head="new"),
                       lambda b: b["index"].update(sha256="new"),
                       lambda b: b.update(coverage="reduced"),
                       lambda b: b["excluded"].append({"path": "private", "reason": "new"}),
                       lambda b: b["files"].append(b["files"][0])):
            changed = copy.deepcopy(before)
            mutate(changed)
            with self.assertRaises(self.runner.Blocked):
                self.runner.compare_protection(before, changed, [])

    @unittest.skipUnless(os.name == "posix", "negative signal return codes on POSIX")
    def test_signal_failure_is_not_pass(self):
        probe = "import os,signal; os.kill(os.getpid(),signal.SIGTERM)"
        self.assertEqual(self.run_fixtures(self.manifest(probe, "pass")), 1)
        report, _ = self.report()
        self.assertEqual(report["commands"][0]["exit_code"], -self.runner.signal.SIGTERM)
        self.assertEqual(report["commands"][1]["status"], "NOT_RUN")

    def test_all_required_tools_preflight_before_any_child(self):
        self.system.missing.add("a05-missing-executable")
        manifest = (*self.manifest("print('not run')"), ("missing", ("a05-missing-executable",)))
        self.assertEqual(self.run_fixtures(manifest), 2)
        report, _ = self.report()
        self.assertEqual(report["status"], "BLOCKED")
        self.assertIn("missing executable", report["reasons"][0])
        self.assertTrue(all(c["status"] == "NOT_RUN" for c in report["commands"]))
        self.assertEqual(self.system.children, [])

    def test_spawn_log_snapshot_errors_never_pass(self):
        for error in ("spawn", "log", "snapshot"):
            with self.subTest(error=error):
                self.system.error = error
                self.assertEqual(self.run_fixtures(), 2)
                last = self.system.reports[-1]
                self.assertEqual(last["status"], "BLOCKED")
                self.assertNotIn("PASS", [c["status"] for c in last["commands"]])
                self.assertEqual(last["commands"][1]["status"], "NOT_RUN")
                self.assertIsNone(last["commands"][0]["stdout"])
                self.assertIsNone(last["commands"][0]["started_at"])

    def test_unwritable_report_no_evidence_claim(self):
        self.system.error = "report"
        self.assertEqual(self.run_fixtures(), 2)
        self.assertIn("could not be safely persisted", self.error_output)
        self.assertNotIn('"status": "PASS"', self.output)
        self.assertEqual(self.system.children, [])

    def test_report_failure_initial_start_completion_final_no_retry(self):
        for target in (1, 3, 4, 5, 6):  # Includes final timing publication: FINALIZING is never PASS.
            with self.subTest(write_number=target):
                calls = []
                original = self.runner.System.write_report
                def fail_write(directory, report):
                    calls.append(copy.deepcopy(report))
                    if len(calls) == target:
                        raise OSError("controlled report failure")
                    original(self.system, directory, report)
                self.system.write_report = fail_write
                previous_children = len(self.system.children)
                # Keep fault cases independent: a failed report can leave an unrecorded
                # stream, which must be preserved rather than guessed to be runner-owned.
                manifest = (("report_failure_" + str(target),
                             (sys.executable, "-B", "-c", "pass")),)
                self.assertEqual(self.run_fixtures(manifest), 2)
                self.assertEqual(len(calls), target)
                self.assertNotIn('"status": "PASS"', self.output)
                if target <= 3:
                    self.assertEqual(len(self.system.children), previous_children)
                else:
                    self.assertEqual(len(self.system.children), previous_children + 1)

    def test_no_input_inventories_or_source_copies_are_persisted(self):
        self.assertEqual(self.run_fixtures(), 0)
        report, directory = self.report()
        self.assertTrue(report["input_stable"])
        self.assertNotIn("files", report)
        self.assertTrue(all(p.name == "results.json" or p.name.endswith(".log")
                            for p in directory.iterdir()))
        self.assertFalse((self.root / "artifacts/validation-runs").exists())

    def test_atomic_replace_error_keeps_previous_report(self):
        directory = self.root / "owned"
        directory.mkdir()
        self.runner.atomic_report(directory, {"status": "RUNNING"})
        before = (directory / "results.json").read_bytes()
        with mock.patch.object(self.runner.os, "replace", side_effect=OSError("fixture")):
            with self.assertRaises(OSError):
                self.runner.atomic_report(directory, {"status": "PASS"})
        self.assertEqual((directory / "results.json").read_bytes(), before)

    def test_exclusive_log_collision_blocks_and_preserves_bytes(self):
        original = self.system.open_log
        def collision(path):
            path.write_bytes(b"existing evidence")
            return original(path)
        self.system.open_log = collision
        self.assertEqual(self.run_fixtures(), 2)
        report, directory = self.report()
        self.assertEqual(report["status"], "BLOCKED")
        self.assertEqual((directory / "probe_0.stdout.log").read_bytes(), b"existing evidence")
        self.assertEqual(self.system.children, [])

    def test_latest_attempt_replaces_old_results_and_logs_without_accumulation(self):
        self.assertEqual(self.run_fixtures(), 0)
        first, directory = self.report()
        self.assertTrue((directory / "probe_1.stdout.log").exists())
        (directory / "user-note.txt").write_text("preserve unfamiliar output")
        (directory / "manual.stdout.log").write_text("not a runner-owned log")
        (directory / "manual.stderr.log").write_text("also not runner-owned")
        self.assertEqual(self.run_fixtures(self.manifest("raise SystemExit(8)")), 1)
        latest, same_directory = self.report()
        self.assertEqual(directory, same_directory)
        self.assertNotEqual(first["run_id"], latest["run_id"])
        self.assertEqual(latest["status"], "FAIL")
        self.assertEqual(len(list(directory.parent.iterdir())), 1)
        self.assertFalse((directory / "probe_1.stdout.log").exists())
        self.assertEqual((directory / "user-note.txt").read_text(), "preserve unfamiliar output")
        self.assertEqual((directory / "manual.stdout.log").read_text(), "not a runner-owned log")
        self.assertEqual((directory / "manual.stderr.log").read_text(), "also not runner-owned")
        self.assertFalse((directory / ".running.lock").exists())

    def test_failed_lock_write_releases_ownership_and_allows_next_attempt(self):
        original = self.runner.Path.open
        for error, expected in ((OSError("fixture write failure"), 2), (KeyboardInterrupt(), 130)):
            class FailedWrite:
                def __init__(self, stream):
                    self.stream = stream
                def __enter__(self):
                    return self
                def __exit__(self, *args):
                    self.stream.close()
                def write(self, data):
                    raise error
            def fail_lock_write(path, *args, **kwargs):
                stream = original(path, *args, **kwargs)
                return FailedWrite(stream) if path.name == ".running.lock" else stream
            with self.subTest(error=type(error).__name__), \
                    mock.patch.object(self.runner.Path, "open", fail_lock_write):
                self.assertEqual(self.run_fixtures(), expected)
            lock = self.root / "artifacts/validation/latest-fixture/.running.lock"
            self.assertFalse(lock.exists())
            self.assertEqual(self.run_fixtures(), 0)

    def test_unrecognized_summary_or_forged_log_reference_preserves_outputs(self):
        self.assertEqual(self.run_fixtures(), 0)
        report, directory = self.report()
        manual = directory / "manual.stdout.log"
        manual.write_text("preserve")
        for altered in ({"status": "personal note"}, dict(report, commands=[
                dict(report["commands"][0], stdout="manual.stdout.log")])):
            summary = directory / "results.json"
            summary.write_text(json.dumps(altered))
            before = summary.read_bytes()
            children = len(self.system.children)
            self.assertEqual(self.run_fixtures(), 2)
            self.assertEqual(len(self.system.children), children)
            self.assertEqual(summary.read_bytes(), before)
            self.assertEqual(manual.read_text(), "preserve")

    def test_active_output_lock_blocks_without_overwriting_another_attempt(self):
        self.assertEqual(self.run_fixtures(), 0)
        _, directory = self.report()
        prior = (directory / "results.json").read_bytes()
        lock = directory / ".running.lock"
        lock.write_text("another-active-run")
        children = len(self.system.children)
        self.assertEqual(self.run_fixtures(), 2)
        self.assertEqual(len(self.system.children), children)
        self.assertEqual(lock.read_text(), "another-active-run")
        self.assertEqual((directory / "results.json").read_bytes(), prior)

    def test_replacing_outputs_rejects_symlinks_without_following_them(self):
        self.assertEqual(self.run_fixtures(), 0)
        _, directory = self.report()
        target = self.root / "preserved.txt"
        target.write_text("preserve")
        log = directory / "probe_0.stdout.log"
        log.unlink()
        log.symlink_to(target)
        children = len(self.system.children)
        self.assertEqual(self.run_fixtures(), 2)
        self.assertEqual(len(self.system.children), children)
        self.assertEqual(target.read_text(), "preserve")
        self.assertTrue(log.is_symlink())
        self.assertFalse((directory / ".running.lock").exists())

    def test_latest_results_are_separate_for_each_profile(self):
        manifest = self.manifest("pass")
        for profile in ("unit", "integration"):
            selected = {"profile": profile, "execution_status": "READY", "commands": [
                {"id": manifest[0][0], "requested_argv": list(manifest[0][1]),
                 "reasons": ["fixture"], "layer": profile}]}
            with mock.patch.object(self.runner, "plan", return_value=selected), redirect_stdout(io.StringIO()):
                self.assertEqual(self.runner.execute(self.root, "implementer", _plan=selected,
                                                    _system=self.system), 0)
        for profile in ("unit", "integration"):
            path = self.root / ("artifacts/validation/latest-" + profile + "/results.json")
            self.assertEqual(json.loads(path.read_text())["selection"]["profile"], profile)

    def test_output_ignore_failure_has_no_outputs(self):
        self.system.ignore_error = True
        self.assertEqual(self.run_fixtures(), 2)
        self.assertFalse((self.root / "artifacts").exists())
        self.assertEqual(self.system.children, [])

    def test_output_symlink_and_non_directory_ancestors(self):
        outside = self.root / "elsewhere"
        outside.mkdir()
        (self.root / "artifacts").symlink_to(outside, target_is_directory=True)
        self.assertEqual(self.run_fixtures(), 2)
        self.assertEqual(list(outside.iterdir()), [])
        (self.root / "artifacts").unlink()
        (self.root / "artifacts").write_text("not a directory")
        self.assertEqual(self.run_fixtures(), 2)
        self.assertEqual(self.system.children, [])

    def test_output_run_symlink_and_escape(self):
        parent = self.root / "artifacts/validation"
        parent.mkdir(parents=True)
        (parent / "latest-fixture").symlink_to(self.root, target_is_directory=True)
        self.assertEqual(self.run_fixtures(), 2)
        self.system.fixed_id = "../../../escape"
        self.assertEqual(self.run_fixtures(), 2)
        self.assertEqual(self.system.children, [])

    def test_output_second_ancestor_symlink_is_rejected(self):
        (self.root / "artifacts").mkdir()
        (self.root / "artifacts/validation").symlink_to(self.root, target_is_directory=True)
        self.assertEqual(self.run_fixtures(), 2)
        self.assertEqual(self.system.children, [])

    def test_root_mismatch_before_output(self):
        self.system.confirm_root = mock.Mock(side_effect=self.runner.Blocked("Git root mismatch"))
        self.assertEqual(self.run_fixtures(), 2)
        self.assertFalse((self.root / "artifacts").exists())

    def test_regular_untracked_deleted_dedup_sorted_chunked_hashes(self):
        (self.root / "untracked.txt").write_bytes(b"z" * 2100003)
        self.system.names += ["source.txt", "deleted.txt"]
        result = self.system.snapshot(self.root)
        files = {f["path"]: f for f in result["files"]}
        self.assertEqual(list(files), sorted(set(self.system.names)))
        self.assertEqual(files["deleted.txt"], {"path": "deleted.txt", "state": "MISSING", "sha256": None})
        self.assertEqual(files["untracked.txt"]["sha256"], hashlib.sha256(b"z" * 2100003).hexdigest())
        self.assertEqual(result["index"]["sha256"], hashlib.sha256(b"fake index bytes").hexdigest())
        (self.root / "fixture-index").unlink()
        self.assertEqual(self.system.snapshot(self.root)["index"]["state"], "MISSING")

    def test_exclusions_are_never_opened_or_statted(self):
        excluded = [c + "/must-not-read" for c in self.runner.EXCLUDED_COMPONENTS]
        excluded += [".env", ".env.example", ".env.sample", "local.env", "foo.env.dev", "a.pem", "b.key",
                     "credentials-dev.json", "secrets.json", "nested/.env", "nested/WTF/private"]
        self.system.names += excluded
        real_hash, real_check = self.runner.hash_file, self.runner.checked_path
        def safe_hash(path):
            self.assertNotIn(str(path.relative_to(self.root)), excluded)
            return real_hash(path)
        def safe_check(root, name):
            self.assertNotIn(name, excluded)
            return real_check(root, name)
        with mock.patch.object(self.runner, "hash_file", side_effect=safe_hash), \
                mock.patch.object(self.runner, "checked_path", side_effect=safe_check):
            result = self.system.snapshot(self.root)
        self.assertEqual({f["path"] for f in result["excluded"]}, set(excluded))
        self.assertIn("Git-visible", result["coverage"])

    def test_excluded_symlink_is_not_followed(self):
        (self.root / ".env.example").symlink_to(self.root / "nonexistent-private-target")
        self.system.names = [".env.example"]
        result = self.system.snapshot(self.root)
        self.assertEqual(result["files"], [])
        self.assertEqual(result["excluded"][0]["path"], ".env.example")

    @unittest.skipUnless(os.name == "posix", "anchored POSIX no-follow content reads")
    def test_changed_ancestor_cannot_redirect_content_read(self):
        safe = self.root / "safe"
        private = self.root / "private"
        safe.mkdir()
        private.mkdir()
        (safe / "file").write_text("included")
        (private / "file").write_text("NEVER READ")
        self.system.names = ["safe/file"]
        original = self.runner.os.open
        replaced = []
        def replace_ancestor(path, flags, *args, **kw):
            if path == "safe" and not replaced:
                safe.rename(self.root / "previous-safe")
                safe.symlink_to(private, target_is_directory=True)
                replaced.append(True)
            return original(path, flags, *args, **kw)
        with mock.patch.object(self.runner.os, "open", side_effect=replace_ancestor):
            with self.assertRaises(OSError):
                self.system.snapshot(self.root)
        self.assertEqual(replaced, [True])

    def test_input_symlink_files_ancestors_and_unsupported_kinds(self):
        (self.root / "link").symlink_to(self.root / "source.txt")
        (self.root / "linked-dir").symlink_to(self.root / "tools", target_is_directory=True)
        (self.root / "directory").mkdir()
        paths = ["link", "linked-dir/run_validation.py", "directory", "../outside", "/etc/passwd"]
        if hasattr(os, "mkfifo"):
            os.mkfifo(self.root / "pipe")
            paths.append("pipe")
        for name in paths:
            with self.subTest(name=name):
                self.system.names = [name]
                with self.assertRaises(self.runner.Blocked):
                    self.system.snapshot(self.root)

    def test_index_symlink_and_input_read_error_block(self):
        index = self.root / "fixture-index"
        index.unlink()
        index.symlink_to(self.root / "source.txt")
        with self.assertRaises(self.runner.Blocked):
            self.system.snapshot(self.root)
        index.unlink()
        with mock.patch.object(self.runner, "hash_file", side_effect=PermissionError("fixture")):
            self.assertEqual(self.run_fixtures(), 2)
        self.assertEqual(self.system.children, [])

    def test_truncated_inventory_is_rejected(self):
        original = self.system.git
        def truncated(root, *args):
            if args[0] == "ls-files":
                return b"source.txt"
            return original(root, *args)
        self.system.git = truncated
        self.assertEqual(self.run_fixtures(), 2)
        self.assertEqual(self.system.children, [])

    def test_source_status_index_head_and_inventory_drift(self):
        for kind in ("source", "status", "index", "head", "inventory"):
            with self.subTest(kind=kind):
                self.system.snapshot_count = 0
                def change(n):
                    if n != 2:
                        return
                    if kind == "source":
                        (self.root / "source.txt").write_text("changed")
                    elif kind == "status":
                        self.system.status += b" M source.txt\0"
                    elif kind == "index":
                        (self.root / "fixture-index").write_text("changed")
                    elif kind == "head":
                        self.system.head += b"changed"
                    else:
                        self.system.names += ["new-missing-file"]
                self.system.on_snapshot = change
                self.assertEqual(self.run_fixtures(), 3)
                report = self.system.reports[-1]
                self.assertEqual(report["status"], "DRIFT")
                self.assertEqual(report["commands"][1]["status"], "NOT_RUN")
        self.assertEqual((self.root / "source.txt").read_text(), "changed")

    def test_final_snapshot_drift_and_snapshot_error_never_pass(self):
        def change(n):
            if n == 3:
                self.system.head = b"changed finally"
        self.system.on_snapshot = change
        self.assertEqual(self.run_fixtures(self.manifest("pass")), 3)
        self.assertEqual(self.system.reports[-1]["status"], "DRIFT")
        self.system.snapshot_count = 0
        def fail_after(n):
            if n == 2:
                raise OSError("snapshot failed after child")
        self.system.on_snapshot = fail_after
        self.assertEqual(self.run_fixtures(), 2)
        self.assertEqual(self.system.reports[-1]["commands"][1]["status"], "NOT_RUN")

    def test_child_failure_plus_drift_both_recorded(self):
        def change(n):
            if n == 2:
                self.system.head = b"drift"
        self.system.on_snapshot = change
        self.assertEqual(self.run_fixtures(self.manifest("raise SystemExit(9)", "pass")), 3)
        report, _ = self.report()
        self.assertEqual(report["commands"][0]["exit_code"], 9)
        self.assertEqual(len(report["reasons"]), 2)
        self.assertIn("child failed", report["reasons"][0])
        self.assertIn("drift", report["reasons"][1])

    @unittest.skipUnless(os.name == "posix", "POSIX process-group behavior")
    def test_interrupt_terminates_reaps_and_kills_group(self):
        self.system.interrupt = True
        grandchild = ("import os,pathlib,signal,time; signal.signal(signal.SIGTERM,signal.SIG_IGN); "
                      "pathlib.Path('ready').write_text(str(os.getpid())); time.sleep(60)")
        probe = ("import signal,subprocess,sys,time; signal.signal(signal.SIGTERM,signal.SIG_IGN); "
                 "subprocess.Popen([sys.executable,'-B','-c'," + repr(grandchild) + "]); time.sleep(60)")
        real_killpg = self.runner.os.killpg
        with mock.patch.object(self.runner.os, "killpg", wraps=real_killpg) as killpg:
            self.assertEqual(self.run_fixtures(self.manifest(probe, "raise AssertionError('not run')")), 130)
            pid = self.system.children[0].pid
            self.assertEqual([c.args for c in killpg.call_args_list],
                             [(pid, self.runner.signal.SIGTERM), (pid, self.runner.signal.SIGKILL)])
        report, _ = self.report()
        self.assertEqual(report["status"], "INTERRUPTED")
        self.assertEqual(report["commands"][0]["status"], "INTERRUPTED")
        self.assertEqual(report["commands"][1]["status"], "NOT_RUN")
        child = self.system.children[0]
        self.assertIsNotNone(child.returncode)
        with self.assertRaises(ProcessLookupError):
            os.kill(child.pid, 0)
        with self.assertRaises(ChildProcessError):
            os.waitpid(child.pid, os.WNOHANG)
        descendant = int((self.root / "ready").read_text())
        proc_status = Path("/proc") / str(descendant) / "status"
        deadline = time.monotonic() + 3
        while proc_status.exists():
            # An orphan zombie is terminated and awaits the host's reaper, not running.
            if "State:\tZ" in proc_status.read_text():
                break
            self.assertLess(time.monotonic(), deadline, "descendant survived process-group kill")
            time.sleep(0.01)

    def test_git_metadata_call_scope_and_optional_locks(self):
        system = self.runner.System()
        with mock.patch.object(system, "which", return_value=sys.executable), \
                mock.patch.object(self.runner.subprocess, "run") as run:
            run.return_value = subprocess.CompletedProcess([], 0, b"head", b"")
            self.assertEqual(system.git(self.root, "rev-parse", "HEAD"), b"head")
            self.assertEqual(run.call_args.kwargs["env"]["GIT_OPTIONAL_LOCKS"], "0")
            self.assertFalse(run.call_args.kwargs["shell"])
            run.return_value.returncode = 1
            with self.assertRaises(self.runner.Blocked):
                system.git(self.root, "rev-parse", "HEAD")
        self.assertEqual(self.run_fixtures(), 0)
        self.assertTrue(all(args[0] in ("rev-parse", "status", "ls-files", "check-ignore")
                            for args in self.system.git_calls))


class CatalogTests(unittest.TestCase):
    def setUp(self):
        self.runner = load_runner()
        self.temp = tempfile.TemporaryDirectory(prefix="tr01-map-", dir=temp_base())
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.components = {
            "a": {"paths": ["CraftArmy/A.lua"], "dependencies": [], "kind": "code"},
            "b": {"paths": ["CraftArmy/B.lua"], "dependencies": ["a", "b"], "kind": "code"},
            "fixture.first": {"paths": ["tests/first.lua"], "dependencies": ["b"], "kind": "fixture"},
            "fixture.second": {"paths": ["tests/second.lua"], "dependencies": ["fixture.first"], "kind": "fixture"},
            "validation.host": {"paths": ["tests/run_profile.lua"], "dependencies": [], "kind": "host"},
        }
        self.catalog = {"schema_version": 2, "components": self.components, "retirements": {},
                        "extended_risks": {"atomicity": {"triggers": ["a"], "suites": ["fixture.second"], "reason": "saved data"}}}
        self.names = []
        for component in self.components.values():
            self.put(component["paths"][0], "error('planning must never execute this input')\n")
        self.system = mock.Mock()
        self.system.git.return_value = b""

    def put(self, path, text):
        target = self.root / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text)
        if path not in self.names:
            self.names.append(path)

    def plan(self, profile="affected", hints=()):
        return self.runner.plan(self.root, profile, hints, _system=self.system,
                                 _catalog=self.catalog, _names=self.names)

    def test_display_counts_support_selects_both_direct_consumers_without_rich_unit_dependency(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        self.assertEqual(components["support.display_counts"], {
            "paths": ["tests/fixtures/display_counts.lua"], "dependencies": [], "kind": "support"})
        self.assertEqual(components["unit.model_counts_lifetime"], {
            "paths": ["tests/unit/test_model_counts_lifetime.lua"],
            "dependencies": ["validation.host", "support.display_counts"], "kind": "fixture"})
        self.assertEqual(components["fixture.cache"]["dependencies"], [
            "support.collection_continuity", "support.display_counts", "support.viewport_widgets",
            "support.viewport_runtime", "support.viewport_scroll", "support.viewport_native"])
        dependencies, pending = set(), ["unit.model_counts_lifetime"]
        while pending:
            owner = pending.pop()
            if owner not in dependencies:
                dependencies.add(owner)
                pending.extend(components[owner]["dependencies"])
        self.assertEqual(dependencies, {
            "unit.model_counts_lifetime", "support.display_counts", "validation.host", "validation.vendor"})
        system = mock.Mock()
        system.git.return_value = b""
        support = self.runner.plan(root, "affected", ["tests/fixtures/display_counts.lua"], _system=system)
        self.assertEqual(support["execution_status"], "READY", support)
        commands = {c.get("component"): c for c in support["commands"] if c["kind"] in
                    ("host", "legacy_integration")}
        self.assertEqual(set(commands), {"fixture.cache", "unit.model_counts_lifetime"})
        for owner, command in commands.items():
            self.assertIn("tests/fixtures/display_counts.lua -> support.display_counts -> dependent:" + owner,
                          command["reasons"])
        unit = self.runner.plan(root, "affected", ["tests/unit/test_model_counts_lifetime.lua"], _system=system)
        self.assertEqual(unit["execution_status"], "READY", unit)
        self.assertEqual([c.get("component") for c in unit["commands"] if c["kind"] in
                          ("host", "legacy_integration")], ["unit.model_counts_lifetime"])
        self.assertFalse(unit["extended_approval"]["required"])

    def test_display_counts_unit_full_discovery_and_support_parse_are_current(self):
        root = SCRIPT.parent.parent
        system = mock.Mock()
        system.git.return_value = b""
        for profile in ("unit", "full"):
            with self.subTest(profile=profile):
                selected = self.runner.plan(root, profile, _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                hosts = [c for c in selected["commands"] if c.get("component") == "unit.model_counts_lifetime"
                         and c["kind"] == "host"]
                self.assertEqual(len(hosts), 1)
                self.assertEqual(hosts[0]["requested_argv"], [
                    "lua5.1", "tests/run_profile.lua", "tests/unit/test_model_counts_lifetime.lua"])
                self.assertIn("tests/fixtures/display_counts.lua", selected["lua_paths"])
                self.assertFalse(any(c["kind"] in ("host", "legacy_integration")
                                     and c.get("component") == "support.display_counts"
                                     for c in selected["commands"]))
                legacy = [c for c in selected["commands"] if c["kind"] == "legacy_integration"]
                self.assertEqual(any(c["path"] == "tests/display_cache.lua" for c in legacy), profile == "full")
                if profile == "full":
                    self.assertIn("parse:tests/fixtures/display_counts.lua",
                                  [c["id"] for c in selected["commands"]])
        system.git.assert_not_called()

    def test_transitive_dependents_helper_edges_cycles_and_determinism(self):
        plan = self.plan(hints=["CraftArmy/A.lua"])
        self.assertEqual(plan["execution_status"], "READY", plan)
        self.assertEqual([c["path"] for c in plan["commands"] if c["kind"] == "legacy_integration"],
                         ["tests/first.lua", "tests/second.lua"])
        self.assertTrue(any("CraftArmy/A.lua -> a -> dependent:fixture.second" in c["reasons"]
                            for c in plan["commands"]))
        self.assertEqual(plan["required_extended"][0]["id"], "atomicity")
        self.names.reverse()
        self.assertEqual(plan, self.plan(hints=["CraftArmy/A.lua"]))
        helper = self.plan(hints=["tests/first.lua"])
        self.assertEqual(len([c for c in helper["commands"] if c["kind"] == "legacy_integration"]), 2)

    def test_automatic_head_changes_and_untracked_are_additive_not_replaceable(self):
        self.system.git.side_effect = [b"CraftArmy/A.lua\0", b"CraftArmy/B.lua\0", b"tests/first.lua\0"]
        plan = self.plan(hints=["docs/new.md"])
        self.assertEqual(plan["changes"], ["CraftArmy/A.lua", "CraftArmy/B.lua", "docs/new.md", "tests/first.lua"])
        self.assertEqual(self.system.git.call_args_list,
                          [mock.call(self.root, "diff", "--no-ext-diff", "--no-renames", "--name-only", "-z", "--cached", "HEAD", "--"),
                           mock.call(self.root, "diff", "--no-ext-diff", "--no-renames", "--name-only", "-z", "--"),
                           mock.call(self.root, "ls-files", "--others", "--exclude-standard", "-z")])
        self.assertEqual(len(plan["classifications"]), 1)

    def changed_inventory(self, staged=b"", unstaged=b"", untracked=b""):
        queries = {
            ("diff", "--no-ext-diff", "--no-renames", "--name-only", "-z", "--cached", "HEAD", "--"): staged,
            ("diff", "--no-ext-diff", "--no-renames", "--name-only", "-z", "--"): unstaged,
            ("ls-files", "--others", "--exclude-standard", "-z"): untracked,
        }
        self.system.git.reset_mock()
        def git(root, *args):
            self.assertEqual(root, self.root)
            self.assertIn(args, queries, "must use lossless separate staged/unstaged no-renames inventories")
            return queries[args]
        self.system.git.side_effect = git
        return queries

    def assert_instruction_classification(self, source):
        selected = self.plan(hints=["docs/additive.md"])
        self.assertEqual(len(self.system.git.call_args_list), 3)
        if source.startswith(".github/"):
            self.assertEqual(selected["execution_status"], "BLOCKED", selected)
            self.assertIn("release input requires primary classification: " + source, selected["reasons"])
        else:
            self.assertEqual(selected["execution_status"], "EMPTY", selected)
            self.assertEqual(selected["commands"], [])
            notice = next(c for c in selected["classifications"] if c["path"] == source)
            self.assertIn("instruction change", notice["classification"])

    def test_rename_instruction_or_workflow_source_to_allowed_docs_blocks_before_children(self):
        for source in ("AGENTS.md", ".github/workflows/check.yml", ".opencode/agents/implementer.md"):
            for phase in ("staged", "unstaged"):
                with self.subTest(source=source, phase=phase):
                    # --no-renames emits both deletion/source and addition/destination names.
                    data = (source + "\0docs/renamed.md\0").encode()
                    self.changed_inventory(**{phase: data})
                    self.assert_instruction_classification(source)

    def test_staged_reverted_instruction_changes_cannot_cancel_before_classification(self):
        for source in ("AGENTS.md", ".github/workflows/check.yml", ".opencode/agents/implementer.md"):
            with self.subTest(source=source):
                # HEAD and working bytes agree; index differs. A combined HEAD->working diff is empty.
                data = (source + "\0").encode()
                self.changed_inventory(staged=data, unstaged=data)
                self.assert_instruction_classification(source)

    def test_instruction_changes_do_not_hide_simultaneous_affected_code(self):
        self.changed_inventory(staged=b"AGENTS.md\0.opencode/agents/implementer.md\0",
                               unstaged=b"CraftArmy/A.lua\0")
        selected = self.plan()
        self.assertEqual(selected["execution_status"], "READY", selected)
        self.assertEqual([c["path"] for c in selected["commands"] if c["kind"] == "legacy_integration"],
                         ["tests/first.lua", "tests/second.lua"])
        self.assertEqual(len(selected["classifications"]), 2)

    def test_code_rename_endpoints_and_staged_reverted_code_stay_affected_with_untracked_hints(self):
        queries = self.changed_inventory(staged=b"CraftArmy/A.lua\0CraftArmy/B.lua\0",
                                         unstaged=b"CraftArmy/A.lua\0", untracked=b"tests/first.lua\0")
        selected = self.plan(hints=["docs/additive.md"])
        self.assertEqual(selected["execution_status"], "READY", selected)
        self.assertEqual(selected["changes"], ["CraftArmy/A.lua", "CraftArmy/B.lua", "docs/additive.md", "tests/first.lua"])
        self.assertEqual([c["path"] for c in selected["commands"] if c["kind"] == "legacy_integration"],
                         ["tests/first.lua", "tests/second.lua"])
        self.assertEqual([call.args[1:] for call in self.system.git.call_args_list], list(queries))
        self.changed_inventory(staged=b"CraftArmy/A.lua\0", unstaged=b"CraftArmy/A.lua\0")
        reverted = self.plan()
        self.assertEqual(reverted["changes"], ["CraftArmy/A.lua"])
        self.assertTrue(any("CraftArmy/A.lua -> a -> dependent:fixture.second" in c["reasons"]
                            for c in reverted["commands"]))

    def test_each_changed_inventory_requires_complete_nul_delimited_names(self):
        for phase in ("staged", "unstaged", "untracked"):
            with self.subTest(phase=phase):
                self.changed_inventory(**{phase: b"CraftArmy/A.lua"})
                selected = self.plan()
                self.assertEqual(selected["execution_status"], "BLOCKED")
                self.assertEqual(selected["reasons"], ["malformed changed-path inventory"])

    def test_empty_unit_and_docs_are_explicit_not_pass(self):
        for plan in (self.plan("unit"), self.plan(hints=["docs/new.md"])):
            self.assertEqual(plan["execution_status"], "EMPTY")
            self.assertEqual(plan["status"], "PLAN_ONLY")
            with mock.patch.object(self.runner.System, "popen", side_effect=AssertionError("child")), \
                    mock.patch.object(self.runner, "new_directory", side_effect=AssertionError("output")), \
                    redirect_stdout(io.StringIO()):
                self.assertEqual(self.runner.execute(self.root, "implementer", _plan=plan), 2)

    def test_unmapped_changed_deleted_new_instruction_and_unsafe_inputs_block(self):
        for path in ("CraftArmy/New.lua", "tests/test_new.py", "tools/new.sh", ".github/a.yml",
                     "../x", "/x", "tests/./first.lua", "tests//first.lua",
                     "tests/first.lua/", "tests\\first.lua", "tests/vendor/../x", "artifacts/private.lua"):
            with self.subTest(path=path):
                self.assertEqual(self.plan(hints=[path])["execution_status"], "BLOCKED")
        self.names.remove("CraftArmy/A.lua")
        deleted = self.plan(hints=["CraftArmy/A.lua"])
        self.assertEqual(deleted["execution_status"], "BLOCKED")
        self.assertIn("missing mapped input", deleted["reasons"][0])

    def test_new_suite_discovery_needs_owner_and_does_not_load_tests(self):
        self.put("tests/unit/test_new.lua", "error('never load while planning')")
        self.assertEqual(self.plan("unit")["execution_status"], "BLOCKED")
        self.components["fixture.unit"] = {"paths": ["tests/unit/test_new.lua"], "dependencies": ["a"], "kind": "fixture"}
        self.assertEqual(self.plan("unit")["execution_status"], "BLOCKED")
        self.components["fixture.unit"]["dependencies"].append("validation.host")
        unit = self.plan("unit")
        self.assertEqual(unit["execution_status"], "READY")
        self.assertEqual(unit["commands"][0]["requested_argv"],
                         ["lua5.1", "tests/run_profile.lua", "tests/unit/test_new.lua"])
        self.assertEqual(self.plan("integration")["discovered"], 3)

    def test_new_python_suite_discovered_without_command_list(self):
        path = "tests/test_added.py"
        self.put(path, "raise AssertionError('planning must not import tests')")
        self.components["fixture.python"] = {"paths": [path], "dependencies": ["a"], "kind": "python_test"}
        selected = self.plan("integration")
        self.assertIn(["python3", "-B", path], [e["requested_argv"] for e in selected["commands"]])

    def test_extended_keeps_normal_protection_and_discloses_overlap(self):
        extended = self.plan("extended")
        self.assertEqual([e["path"] for e in extended["commands"]], ["tests/second.lua"])
        normal = self.plan("integration")
        self.assertIn("tests/second.lua", [e["path"] for e in normal["commands"]])
        self.assertIn("no extra case workload", extended["required_extended"][0]["coverage"])

    def test_historical_blockers_are_nonoverridable_and_preflight_before_all_children(self):
        for path in self.runner.HISTORICAL_BLOCKERS:
            with self.subTest(path=path):
                self.components["historical"] = {"paths": [path], "dependencies": [],
                                                "kind": "historical_snapshot"}
                self.put(path, "raise AssertionError('never execute historical checks')")
                selected = self.plan("full")
                self.assertEqual(selected["execution_status"], "READY")
                self.assertEqual(selected["historical_snapshots"][0]["path"], path)
                self.assertFalse(any(c["path"] == path for c in selected["commands"]))
                with mock.patch.object(self.runner.System, "popen", side_effect=AssertionError("any child")), \
                        mock.patch.object(self.runner, "new_directory", side_effect=AssertionError("output")), \
                        redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()):
                    # Fault injection cannot turn a known historical path into a normal child.
                    selected["commands"].insert(0, {"id": "injected", "path": path, "kind": "structure",
                        "requested_argv": ["python3", "-B", path], "blocked_reason": None})
                    self.assertEqual(self.runner.execute(self.root, "implementer", _plan=selected), 2)
                    for alias in (path, "./" + path, "tests/../" + path, str(self.root / path)):
                        self.assertEqual(self.runner.execute(self.root, "implementer", _manifest=(
                            ("injected", ("python3", "-B", alias)),)), 2)
                    snapshot_plan = copy.deepcopy(selected)
                    snapshot_plan["commands"] = [selected["historical_snapshots"][0]]
                    self.assertNotIn("requested_argv", snapshot_plan["commands"][0])
                    self.assertEqual(self.runner.execute(self.root, "implementer", _plan=snapshot_plan), 2)
                self.names.remove(path)
                del self.components["historical"]

    def test_duplicate_owner_inventory_symlinks_and_unsupported_suite_rejected(self):
        self.names.append(self.names[0])
        self.assertEqual(self.plan()["execution_status"], "BLOCKED")
        self.names.pop()
        self.components["duplicate"] = copy.deepcopy(self.components["a"])
        self.assertEqual(self.plan()["execution_status"], "BLOCKED")
        del self.components["duplicate"]
        path = self.root / "CraftArmy/A.lua"
        path.unlink()
        path.symlink_to(self.root / "CraftArmy/B.lua")
        self.assertEqual(self.plan()["execution_status"], "BLOCKED")
        path.unlink()
        path.write_text("-- fixture")
        self.put("tests/unknown.sh", "exit 0")
        self.components["unknown"] = {"paths": ["tests/unknown.sh"], "dependencies": [], "kind": "code"}
        self.assertEqual(self.plan()["execution_status"], "BLOCKED")

    def test_suite_paths_cannot_be_relabelled_as_plain_code_or_instructions_as_static(self):
        for path in ("tests/missed.lua", "tests/helpers/missed.lua"):
            self.put(path, "error('unclassified test')")
            self.components["missed"] = {"paths": [path], "dependencies": [], "kind": "code"}
            self.assertEqual(self.plan("full")["execution_status"], "BLOCKED")
            self.names.remove(path)
        del self.components["missed"]
        self.put(".github/workflow.json", "{}")
        self.components["instructions"] = {"paths": [".github/workflow.json"], "dependencies": [], "kind": "static"}
        self.assertEqual(self.plan(hints=[".github/workflow.json"])["execution_status"], "BLOCKED")

    def test_excluded_catalog_path_is_rejected_before_stat_or_read(self):
        self.components["private"] = {"paths": [".env"], "dependencies": [], "kind": "static"}
        self.put(self.runner.CATALOG, json.dumps(self.catalog))
        original = self.runner.checked_path
        def safe_check(root, name):
            self.assertNotEqual(name, ".env", "catalog must not stat excluded path")
            return original(root, name)
        with mock.patch.object(self.runner, "checked_path", side_effect=safe_check), \
                self.assertRaisesRegex(self.runner.Blocked, "excluded"):
            self.runner.load_catalog(self.root)

    def test_catalog_schema_duplicate_json_keys_and_unknown_dependencies(self):
        self.put(self.runner.CATALOG, json.dumps(self.catalog))
        self.assertEqual(self.runner.load_catalog(self.root), self.catalog)
        target = self.root / self.runner.CATALOG
        invalid = ["{\"schema_version\":1,\"schema_version\":1}", "[]"]
        for change in (lambda c: c.update(schema_version=99),
                       lambda c: c["components"]["a"].update(dependencies=["missing"]),
                       lambda c: c["components"]["a"].update(paths=["../x"]),
                       lambda c: c["components"]["a"].update(command=["true"]),
                       lambda c: c["components"]["a"].update(paths=["CraftArmy/*.lua"]),
                       lambda c: c["components"].update(alias=copy.deepcopy(c["components"]["a"]))):
            changed = copy.deepcopy(self.catalog)
            change(changed)
            invalid.append(json.dumps(changed))
        for content in invalid:
            target.write_text(content)
            with self.subTest(content=content), self.assertRaises((self.runner.Blocked, TypeError)):
                self.runner.load_catalog(self.root)

    def test_discovery_prunes_private_outputs_and_rejects_links_without_reading_them(self):
        (self.root / "artifacts").symlink_to(self.root / "unavailable-private-target")
        (self.root / ".env").symlink_to(self.root / "unavailable-private-target")
        found = self.runner.inventory(self.root)
        self.assertEqual(found, sorted(self.names))
        (self.root / "tests/link.lua").symlink_to(self.root / "unavailable-private-target")
        with self.assertRaises(self.runner.Blocked):
            self.runner.inventory(self.root)

    def test_actual_tooling_affected_plan_never_selects_addon_runtime(self):
        system = mock.Mock()
        system.git.return_value = b""
        for path in ("tools/run_validation.py", "tests/validation_catalog.json", "tests/run_profile.lua",
                     "tests/vendor/luaunit/luaunit.lua", ".luacheckrc", ".styluaignore", ".stylua.toml"):
            with self.subTest(path=path):
                selected = self.runner.plan(SCRIPT.parent.parent, "affected", [path], _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                self.assertFalse(any(c["kind"] == "legacy_integration" for c in selected["commands"]))
                self.assertFalse(any(c["blocked_reason"] for c in selected["commands"]))
                self.assertIn("tests/test_validation_runner.py", [e["path"] for e in selected["commands"]])
                if path in (".luacheckrc", ".styluaignore", ".stylua.toml"):
                    self.assertTrue({"foundation_integrity", "luacheck", "stylua", "whitespace"} <=
                                    {c["id"] for c in selected["commands"]})
                    self.assertFalse(any(c["kind"] in ("host", "legacy_integration")
                                         for c in selected["commands"]))
        policy = self.runner.plan(SCRIPT.parent.parent, "affected", [".gitignore"], _system=system)
        self.assertEqual(policy["execution_status"], "READY")
        self.assertNotIn("tools/check_guide_probe.py", [e["path"] for e in policy["commands"]])
        self.assertIn("tools/check_guide_probe.py", [e["path"] for e in policy["historical_snapshots"] if e["affected"]])

    def current_checker_fixture(self):
        self.components["structure.current"] = {"paths": ["tools/check_current_structure.py"], "dependencies": [], "kind": "structure"}
        self.components["current.tests"] = {"paths": ["tests/test_current_structure.py"], "dependencies": ["structure.current"], "kind": "python_test"}
        for path in ("tools/check_current_structure.py", "tests/test_current_structure.py"):
            self.put(path, "raise AssertionError('planning must not execute checker/tests')\n")

    def test_all_current_documents_select_bounded_static_not_addon_or_python_runtime(self):
        self.current_checker_fixture()
        for path in self.runner.CURRENT_DOCUMENTS:
            with self.subTest(path=path):
                selected = self.plan(hints=[path])
                if path == "AGENTS.md":
                    self.assertEqual(selected["execution_status"], "EMPTY")
                    self.assertIn("instruction change", selected["classifications"][0]["classification"])
                    continue
                self.assertEqual(selected["schema_version"], 4)
                self.assertEqual(selected["execution_status"], "READY", selected)
                self.assertEqual({c["id"] for c in selected["commands"]}, {
                    "structure:tools/check_current_structure.py", "foundation_integrity", "whitespace"})
                self.assertTrue(all(c["layer"] == "static" for c in selected["commands"]))
                command = next(c for c in selected["commands"] if c["path"])
                self.assertIn(path + " -> current-document policy -> tools/check_current_structure.py", command["reasons"])
                self.assertIn("no product-runtime evidence", selected["classifications"][0]["classification"])
        self.assertEqual(self.plan(hints=["docs/unknown-new.md"])["execution_status"], "EMPTY")

    def test_current_doc_requires_current_owner_and_genuine_missing_checker_blocks(self):
        selected = self.plan(hints=["README.md"])
        self.assertEqual(selected["execution_status"], "BLOCKED")
        self.assertIn("mapped current structural checker", selected["reasons"][0])
        self.current_checker_fixture()
        self.names.remove("tools/check_current_structure.py")
        selected = self.plan(hints=["README.md"])
        self.assertEqual(selected["execution_status"], "BLOCKED")
        self.assertIn("missing mapped input", selected["reasons"][0])

    def test_unknown_code_and_instruction_still_block_with_current_doc_selection(self):
        self.current_checker_fixture()
        for path in ("CraftArmy/Unmapped.lua", "tests/test_unknown.py", ".github/check.yml"):
            with self.subTest(path=path):
                selected = self.plan(hints=["README.md", path])
                self.assertEqual(selected["execution_status"], "BLOCKED")
                self.assertEqual(selected["commands"], [])

    def test_historical_kind_is_exact_known_paths_not_arbitrary_coverage_escape(self):
        original = copy.deepcopy(self.catalog)
        for path in ("tests/first.lua", "CraftArmy/A.lua", "tests/hidden.py", "tools/check_hidden.py"):
            self.catalog = copy.deepcopy(original)
            self.components = self.catalog["components"]
            for component in self.components.values():
                if path in component["paths"]:
                    component["kind"] = "historical_snapshot"
                    break
            else:
                self.components["hidden"] = {"paths": [path], "dependencies": [], "kind": "historical_snapshot"}
                self.put(path, "raise AssertionError('not an exemption')\n")
            with self.subTest(path=path):
                selected = self.plan("full")
                self.assertEqual(selected["execution_status"], "BLOCKED")
                self.assertIn("reserved for exactly three known paths", selected["reasons"][0])
        self.catalog = original
        self.components = original["components"]
        for path in self.runner.HISTORICAL_BLOCKERS:
            self.components["wrong"] = {"paths": [path], "dependencies": [], "kind": "python_test"}
            self.assertEqual(self.plan("full")["execution_status"], "BLOCKED")
        del self.components["wrong"]

    def test_schema3_all_profile_historical_visibility_and_normal_inventory(self):
        root = SCRIPT.parent.parent
        system = mock.Mock(); system.git.return_value = b""
        normal_hosts = {
            "unit": {"unit.capabilities", "unit.enchants", "unit.startup",
                       "unit.core_validation", "unit.core_oversized", "unit.model_counts_lifetime", "unit.frame_batch",
                       "unit.knowledge_native"},
            "integration": {"integration.cooking", "integration.startup", "integration.core_validation",
                              "integration.storage_ownership", "integration.storage_batch", "integration.storage_migration",
                               "integration.storage_reentry", "integration.dashboard_redraw",
                                 "integration.dashboard_scroll_queue", "integration.dashboard_native_ui",
                                  "integration.dashboard_cleanup",
                                  "integration.knowledge_lifecycle", "integration.knowledge_storage",
                                  "integration.embedded_native_seed",
                               "integration.native_input", "integration.native_publication", "integration.native_repair",
                               "integration.native_tool_letters",
                               "integration.native_movement", "integration.native_scheduling",
                               "integration.native_qualification", "integration.native_surfaces",
                               "integration.native_lifecycle", "integration.native_containment", "integration.native_collection",
                                "integration.core_oversized", "integration.ready_scrolling", "integration.scroll_budgets", "integration.scroll_surfaces", "integration.scroll_revocation", "integration.scroll_ownership", "integration.scroll_handoff",
                             "integration.viewport_fixtures", "integration.viewport_runtime",
                               "integration.legacy_scroll_admission",
                               "integration.legacy_scroll_ownership",
                              "integration.legacy_scroll_budgets", "integration.legacy_scroll_surfaces"},
        }
        for profile in self.runner.PROFILES:
            selected = self.runner.plan(root, profile, _system=system)
            with self.subTest(profile=profile):
                self.assertEqual(selected["schema_version"], 4)
                self.assertEqual(selected["execution_status"], "EMPTY" if profile == "affected" else "READY", selected)
                self.assertEqual({e["path"] for e in selected["historical_snapshots"]}, set(self.runner.HISTORICAL_BLOCKERS))
                for entry in selected["historical_snapshots"]:
                    self.assertEqual(entry["kind"], "historical_snapshot")
                    self.assertEqual(entry["execution_status"], "PROHIBITED")
                    self.assertFalse(entry["executed"])
                    self.assertNotIn("requested_argv", entry)
                    self.assertTrue(entry["current_replacements"])
                    self.assertIn("old source/context only", entry["context_limit"])
                self.assertFalse(any(e["path"] in self.runner.HISTORICAL_BLOCKERS for e in selected["commands"]))
                if profile in ("full", "integration"):
                    self.assertEqual(len([c for c in selected["commands"] if c["kind"] == "legacy_integration"]), 13)
                    self.assertIn("tests/test_current_structure.py", [c["path"] for c in selected["commands"]])
                if profile in ("full", "integration", "unit"):
                    expected = (normal_hosts["unit"] | normal_hosts["integration"]
                                if profile == "full" else normal_hosts[profile])
                    hosts = [c for c in selected["commands"] if c["kind"] == "host"]
                    self.assertEqual(len(hosts), len(expected))
                    self.assertEqual({c["component"] for c in hosts}, expected)

    def test_startup_support_unit_edges_risks_and_retirement_are_current(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        self.assertEqual(catalog["schema_version"], 2)
        self.assertEqual(catalog["components"]["support.startup"], {
            "paths": ["tests/fixtures/startup_recovery.lua"], "dependencies": [], "kind": "support"})
        self.assertEqual(catalog["components"]["unit.startup"], {
            "paths": ["tests/unit/test_startup_recovery.lua"], "dependencies": [
                "validation.host", "support.startup", "ca.core", "ca.storage", "ca.data", "ca.viewmodel", "ca.dashboard"],
            "kind": "fixture"})
        expected = {
            "display_ownership": (["ca.dashboard", "integration.storage_batch", "integration.storage_reentry",
                                   "integration.dashboard_redraw", "integration.dashboard_scroll_queue", "integration.dashboard_native_ui",
                                   "integration.dashboard_cleanup",
                                    "integration.native_publication", "integration.native_repair", "integration.native_input",
                                    "integration.native_tool_letters",
                                    "integration.native_movement", "integration.native_scheduling",
                                    "integration.native_qualification", "integration.native_surfaces",
                                    "integration.native_lifecycle", "integration.native_containment", "integration.native_collection",
                                          "integration.legacy_scroll_budgets", "integration.legacy_scroll_surfaces", "integration.legacy_scroll_admission", "integration.legacy_scroll_ownership", "integration.scroll_budgets", "integration.scroll_surfaces", "integration.scroll_revocation", "integration.scroll_ownership", "integration.scroll_handoff"], ["fixture.transactions", "fixture.diff",
                 "fixture.setter", "unit.startup", "integration.startup",
                  "integration.ready_scrolling", "integration.viewport_runtime", "extended.startup", "integration.storage_batch", "integration.storage_reentry",
                   "integration.dashboard_redraw", "integration.dashboard_scroll_queue", "integration.dashboard_native_ui",
                   "integration.dashboard_cleanup",
                    "integration.native_publication", "integration.native_repair", "integration.native_input",
                    "integration.native_tool_letters",
                    "integration.native_movement", "integration.native_scheduling",
                    "integration.native_qualification", "integration.native_surfaces",
                    "integration.native_lifecycle", "integration.native_containment", "integration.native_collection",
                         "integration.legacy_scroll_budgets", "integration.legacy_scroll_surfaces", "integration.legacy_scroll_admission", "integration.legacy_scroll_ownership", "integration.scroll_budgets", "integration.scroll_surfaces", "integration.scroll_revocation", "integration.scroll_ownership", "integration.scroll_handoff"]),
            "collection_continuity": (["ca.collectors", "ca.commands", "integration.storage_batch", "integration.storage_reentry",
                   "integration.dashboard_redraw", "integration.dashboard_scroll_queue", "integration.dashboard_native_ui", "integration.dashboard_cleanup", "integration.scroll_handoff"], ["fixture.collection", "fixture.refresh",
                 "fixture.fontstring", "fixture.cache", "unit.startup", "integration.startup", "extended.startup",
                 "integration.storage_batch", "integration.storage_reentry", "integration.dashboard_redraw",
                   "integration.dashboard_scroll_queue", "integration.dashboard_native_ui", "integration.dashboard_cleanup", "integration.scroll_handoff"]),
        }
        for risk, (triggers, suites) in expected.items():
            extra = ["integration.knowledge_lifecycle"] + (["integration.native_collection"] if risk == "collection_continuity" else [])
            self.assertEqual(catalog["extended_risks"][risk]["triggers"], triggers + extra)
            self.assertEqual(catalog["extended_risks"][risk]["suites"], suites + extra)
        self.assertEqual(catalog["retirements"], {
            "tests/cooking_enchant.lua": {
                "replacements": ["unit.capabilities", "unit.enchants", "integration.cooking"],
                "evidence": "docs/references/testing-redesign.md#tr02-coverage-map"},
            "tests/startup_recovery.lua": {
                "replacements": ["unit.startup", "integration.startup", "extended.startup"],
                "evidence": "docs/references/test-categorisation.md#tr06-startup-retirement-mapping"},
            "tests/legacy_ready_scroll.lua": {
                "replacements": ["integration.legacy_scroll_budgets", "integration.legacy_scroll_surfaces",
                                 "integration.legacy_scroll_admission", "integration.legacy_scroll_ownership"],
                "evidence": "docs/references/test-categorisation.md#l01l04-legacy-scroll-replacement"},
            "tests/scroll_performance.lua": {
                "replacements": ["integration.scroll_budgets", "integration.scroll_surfaces",
                                 "integration.scroll_revocation", "integration.scroll_ownership",
                                 "integration.scroll_handoff"],
                "evidence": "docs/references/test-categorisation.md#s01s05-scroll-performance-retirement"},
            "tests/native_viewport.lua": {
                "replacements": NATIVE_REPLACEMENTS,
                "evidence": "docs/references/test-categorisation.md#native-viewport-owner-retirement"},
        })
        system = mock.Mock(); system.git.return_value = b""
        selected = self.runner.plan(root, "affected", ["tests/fixtures/startup_recovery.lua"], _system=system)
        self.assertEqual(selected["execution_status"], "READY", selected)
        self.assertEqual([c["path"] for c in selected["commands"] if c["kind"] == "host"],
                         ["tests/unit/test_startup_recovery.lua"])
        self.assertFalse(any(c["kind"] == "legacy_integration" for c in selected["commands"]))
        self.assertFalse(any(c["path"] == "tests/fixtures/startup_recovery.lua" for c in selected["commands"]))
        self.assertIn("parse:tests/fixtures/startup_recovery.lua", [c["id"] for c in selected["commands"]])
        self.assertTrue(any("tests/fixtures/startup_recovery.lua -> support.startup -> dependent:unit.startup" in r
                            for c in selected["commands"] for r in c["reasons"]))
        dashboard = self.runner.plan(root, "affected", ["CraftArmy/Dashboard.lua"], _system=system)
        self.assertIn("tests/unit/test_startup_recovery.lua", [c["path"] for c in dashboard["commands"]])
        self.assertNotIn("tests/startup_recovery.lua", [c["path"] for c in dashboard["commands"]])
        self.assertEqual({c["path"] for c in dashboard["historical_snapshots"]}, set(self.runner.HISTORICAL_BLOCKERS))

    def test_startup_staged_unstaged_support_and_retired_inputs_remain_lossless(self):
        root = SCRIPT.parent.parent
        system = mock.Mock()
        system.git.side_effect = [b"tests/fixtures/startup_recovery.lua\0", b"tests/cooking_enchant.lua\0",
                                  b"tests/unit/test_startup_recovery.lua\0"]
        selected = self.runner.plan(root, "affected", _system=system)
        self.assertEqual(selected["execution_status"], "READY", selected)
        self.assertEqual({c["path"] for c in selected["commands"] if c["kind"] == "host"}, {
            "tests/unit/test_startup_recovery.lua", "tests/unit/test_profession_capabilities.lua",
            "tests/unit/test_item_enchants.lua", "tests/integration/test_cooking_enchant.lua"})
        self.assertFalse(any(c["kind"] == "legacy_integration" for c in selected["commands"]))
        self.assertEqual(selected["changes"], ["tests/cooking_enchant.lua", "tests/fixtures/startup_recovery.lua",
                                              "tests/unit/test_startup_recovery.lua"])
        self.assertEqual(len(system.git.call_args_list), 3)
        system.git.side_effect = None; system.git.return_value = b""
        unknown = self.runner.plan(root, "affected", ["tests/fixtures/startup_unknown.lua"], _system=system)
        self.assertEqual(unknown["execution_status"], "BLOCKED")
        self.assertIn("unmapped changed path", unknown["reasons"][0])

    def test_historical_changes_are_explained_without_reading_old_source_bodies(self):
        root = SCRIPT.parent.parent
        system = mock.Mock(); system.git.return_value = b""
        original = self.runner.input_stream
        def safe(path):
            self.assertNotIn(path.relative_to(root).as_posix(), self.runner.HISTORICAL_BLOCKERS)
            return original(path)
        with mock.patch.object(self.runner, "input_stream", side_effect=safe):
            for path in self.runner.HISTORICAL_BLOCKERS:
                selected = self.runner.plan(root, "affected", [path], _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                historical = next(e for e in selected["historical_snapshots"] if e["path"] == path)
                self.assertTrue(historical["affected"])
                self.assertTrue(any(path in reason for reason in historical["reasons"]))
                self.assertFalse(any(c["path"] in self.runner.HISTORICAL_BLOCKERS for c in selected["commands"]))

    def test_current_tooling_edges_select_regressions_without_addon_runtime(self):
        root = SCRIPT.parent.parent
        system = mock.Mock(); system.git.return_value = b""
        for path in ("tools/check_current_structure.py", "tools/run_validation.py", "tests/validation_catalog.json"):
            selected = self.runner.plan(root, "affected", [path], _system=system)
            self.assertEqual(selected["execution_status"], "READY", selected)
            self.assertTrue({"tests/test_validation_runner.py", "tests/test_current_structure.py", "tools/check_current_structure.py"}
                            <= {c["path"] for c in selected["commands"]})
            self.assertFalse(any(c["kind"] in ("host", "legacy_integration") for c in selected["commands"]))

    def test_pinned_vendor_identity_and_foundation_refuses_changes(self):
        root = SCRIPT.parent.parent
        for path, sha in self.runner.VENDOR.items():
            self.assertEqual(hashlib.sha256((root / path).read_bytes()).hexdigest(), sha)
        with mock.patch.object(self.runner, "load_catalog", return_value={}), \
                mock.patch.object(self.runner, "hash_file", return_value="unexpected bytes"):
            with self.assertRaisesRegex(self.runner.Blocked, "pinned vendor bytes changed"):
                self.runner.validate_foundation(root)

    def test_real_discovery_tracks_owned_lua_additions_and_missing_inputs(self):
        additions = {
            "CraftArmy/Nested/Added.lua": ("added.ca", "code"),
            "CraftArmy_Diagnostics/Nested/Added.lua": ("added.diag", "code"),
            "CraftArmy_GuideProbe/Nested/Added.lua": ("added.probe", "code"),
            "tests/fixtures/added.lua": ("added.support", "support"),
        }
        for path in additions:
            self.put(path, "error('planning must never execute this input')\n")
        unowned = self.runner.plan(self.root, "full", _system=self.system, _catalog=self.catalog)
        self.assertEqual(unowned["execution_status"], "BLOCKED", unowned)
        self.assertEqual(unowned["commands"], [])
        self.assertEqual(unowned["reasons"], ["unmapped discovery input: CraftArmy/Nested/Added.lua"])
        for path, (owner, kind) in additions.items():
            self.components[owner] = {"paths": [path], "dependencies": [], "kind": kind}
        expected_lua = sorted([
            "CraftArmy/A.lua", "CraftArmy/B.lua", "tests/first.lua",
            "tests/second.lua", "tests/run_profile.lua",
            "CraftArmy/Nested/Added.lua", "CraftArmy_Diagnostics/Nested/Added.lua",
            "CraftArmy_GuideProbe/Nested/Added.lua", "tests/fixtures/added.lua",
        ])
        expected_parses = {"parse:" + path: ["luac5.1", "-p", path] for path in expected_lua}
        roots = {"CraftArmy", "CraftArmy_Diagnostics", "CraftArmy_GuideProbe", "tests"}
        for profile, hints in (("full", ()), ("affected", tuple(additions))):
            selected = self.runner.plan(self.root, profile, hints,
                                        _system=self.system, _catalog=self.catalog)
            self.assertEqual(selected["status"], "PLAN_ONLY")
            self.assertEqual(selected["execution_status"], "READY", selected)
            self.assertEqual(selected["lua_paths"], expected_lua)
            self.assertEqual({c["id"]: c["requested_argv"] for c in selected["commands"]
                              if c["id"].startswith("parse:")}, expected_parses)
            for tool in ("luacheck", "stylua"):
                command = next(c for c in selected["commands"] if c["id"] == tool)
                self.assertTrue(roots <= set(command["requested_argv"]))
            self.assertFalse(any(c["path"] in additions for c in selected["commands"]))
        (self.root / "tests/fixtures/added.lua").unlink()
        missing = self.runner.plan(self.root, "full", _system=self.system, _catalog=self.catalog)
        self.assertEqual(missing["execution_status"], "BLOCKED", missing)
        self.assertEqual(missing["commands"], [])
        self.assertEqual(missing["reasons"], ["missing mapped input: tests/fixtures/added.lua"])
        with mock.patch.object(self.runner, "new_directory",
                               side_effect=AssertionError("blocked plan created output")) as output, \
                mock.patch.object(self.runner.System, "popen",
                                  side_effect=AssertionError("blocked plan launched child")) as child, \
                redirect_stdout(io.StringIO()):
            self.assertEqual(self.runner.execute(self.root, "implementer", _plan=missing), 2)
        output.assert_not_called()
        child.assert_not_called()

    def test_retired_cooking_hint_selects_three_hosts_and_preserves_profession_risk_coverage(self):
        system = mock.Mock()
        system.git.return_value = b""
        inputs = ["tests/cooking_enchant.lua"]
        selected = self.runner.plan(SCRIPT.parent.parent, "affected", inputs, _system=system)
        self.assertEqual(selected["execution_status"], "READY", selected)
        self.assertEqual([c["path"] for c in selected["commands"] if c["kind"] == "legacy_integration"],
                         [])
        self.assertEqual({c["component"] for c in selected["commands"] if c["kind"] == "host"},
                         {"unit.capabilities", "unit.enchants", "integration.cooking"})
        self.assertFalse(any(c["blocked_reason"] for c in selected["commands"]))
        catalog = self.runner.load_catalog(SCRIPT.parent.parent)
        self.assertEqual(selected["retirements"], [{
            "path": "tests/cooking_enchant.lua",
            "replacements": ["unit.capabilities", "unit.enchants", "integration.cooking"],
            "evidence": "docs/references/testing-redesign.md#tr02-coverage-map"}, {
            "path": "tests/legacy_ready_scroll.lua",
            "replacements": ["integration.legacy_scroll_budgets", "integration.legacy_scroll_surfaces",
                             "integration.legacy_scroll_admission", "integration.legacy_scroll_ownership"],
            "evidence": "docs/references/test-categorisation.md#l01l04-legacy-scroll-replacement"}, {
            "path": "tests/native_viewport.lua",
            "replacements": NATIVE_REPLACEMENTS,
            "evidence": "docs/references/test-categorisation.md#native-viewport-owner-retirement"}, {
            "path": "tests/scroll_performance.lua",
            "replacements": ["integration.scroll_budgets", "integration.scroll_surfaces",
                             "integration.scroll_revocation", "integration.scroll_ownership",
                             "integration.scroll_handoff"],
            "evidence": "docs/references/test-categorisation.md#s01s05-scroll-performance-retirement"}, {
            "path": "tests/startup_recovery.lua",
            "replacements": ["unit.startup", "integration.startup", "extended.startup"],
            "evidence": "docs/references/test-categorisation.md#tr06-startup-retirement-mapping"}])
        for command in selected["commands"]:
            if command["kind"] == "host":
                self.assertTrue(any("tests/cooking_enchant.lua -> retirement:docs/references/testing-redesign.md#tr02-coverage-map"
                                    in reason for reason in command["reasons"]))
        self.assertNotIn("fixture.cooking", catalog["components"])
        self.assertNotIn("fixture.cooking", catalog["extended_risks"]["profession_evidence"]["suites"])
        self.assertTrue({"unit.capabilities", "unit.enchants", "integration.cooking"}
                         <= set(catalog["extended_risks"]["profession_evidence"]["suites"]))
        self.assertFalse((SCRIPT.parent.parent / "tests/cooking_enchant.lua").exists())
        self.assertFalse(any(c["id"] == "parse:tests/cooking_enchant.lua" for c in selected["commands"]))
        # A deletion discovered by the preserved staged/unstaged union has the same closure
        # as an additive retired-path hint. No real Git mutation or old-source execution.
        system.git.side_effect = [b"tests/cooking_enchant.lua\0", b"", b""]
        automatic = self.runner.plan(SCRIPT.parent.parent, "affected", _system=system)
        for field in ("commands", "changes", "retirements", "execution_status"):
            self.assertEqual(automatic[field], selected[field])

    def retirement_fixture(self):
        paths = ["tests/unit/test_one.lua", "tests/unit/test_two.lua", "tests/integration/test_three.lua"]
        replacements = []
        for index, path in enumerate(paths):
            owner = "host." + str(index)
            replacements.append(owner)
            self.components[owner] = {"paths": [path], "dependencies": ["validation.host", "a"], "kind": "fixture"}
            self.put(path, "error('planning must not load replacements')\n")
        self.put("docs/coverage.md", '<a id="coverage-map"></a>\n')
        self.catalog["retirements"] = {"tests/retired.lua": {
            "replacements": replacements, "evidence": "docs/coverage.md#coverage-map"}}
        return replacements

    def assert_plan_blocked_before_children(self):
        selected = self.plan("unit")
        self.assertEqual(selected["execution_status"], "BLOCKED", selected)
        with mock.patch.object(self.runner.System, "popen", side_effect=AssertionError("child")), \
                mock.patch.object(self.runner, "new_directory", side_effect=AssertionError("output")), \
                redirect_stdout(io.StringIO()):
            self.assertEqual(self.runner.execute(self.root, "implementer", _plan=selected), 2)

    def retirement_cycle_fixture(self):
        replacements = self.retirement_fixture()
        # Genuine addon-code SCC below an acyclic support owner, not setUp's b self-loop.
        self.components["a"]["dependencies"] = ["b"]
        self.components["b"]["dependencies"] = ["a"]
        self.components["support.entry"] = {
            "paths": ["tests/fixtures/entry.lua"], "dependencies": ["a"], "kind": "support"}
        self.put("tests/fixtures/entry.lua", "error('planning must not load support')\n")
        for owner in replacements:
            self.components[owner]["dependencies"] = ["validation.host", "support.entry"]
        return replacements

    def assert_retirement_blocked_all_profiles(self, reason):
        with mock.patch.object(self.runner.System, "popen", side_effect=AssertionError("child")) as child, \
                mock.patch.object(self.runner, "new_directory", side_effect=AssertionError("output")) as output, \
                redirect_stdout(io.StringIO()):
            for profile in self.runner.PROFILES:
                with self.subTest(profile=profile):
                    selected = self.plan(profile, ["tests/retired.lua"])
                    self.assertEqual(selected["execution_status"], "BLOCKED", selected)
                    self.assertEqual(selected["commands"], [])
                    self.assertIn(reason, selected["reasons"][0])
                    self.assertEqual(self.runner.execute(self.root, "implementer", _plan=selected), 2)
            child.assert_not_called()
            output.assert_not_called()
        self.assertFalse((self.root / "artifacts").exists())

    def reverse_retirement_graph_order(self):
        for component in self.components.values():
            component["dependencies"].reverse()
        self.catalog["components"] = self.components = dict(reversed(list(self.components.items())))
        self.names.reverse()

    def test_retirement_accepts_complete_addon_code_scc_below_support_in_any_order(self):
        replacements = self.retirement_cycle_fixture()
        # Two shared/diamond paths must not mistake an already visited node for a cycle.
        for name in ("left", "right"):
            path = "tests/fixtures/" + name + ".lua"
            self.components["support." + name] = {
                "paths": [path], "dependencies": ["support.entry", "b"], "kind": "support"}
            self.put(path, "error('never load')\n")
        self.components[replacements[0]]["dependencies"].extend(["support.left", "support.right"])
        for reverse in (False, True):
            if reverse:
                self.reverse_retirement_graph_order()
            for profile in self.runner.PROFILES:
                with self.subTest(reverse=reverse, profile=profile):
                    selected = self.plan(profile, ["tests/retired.lua"])
                    self.assertEqual(selected["execution_status"], "READY", selected)
                    self.assertNotIn("tests/retired.lua", selected["lua_paths"])
                    self.assertFalse(any(c["path"] == "tests/retired.lua" for c in selected["commands"]))
                    if profile == "affected":
                        self.assertEqual({c["component"] for c in selected["commands"] if c["kind"] == "host"},
                                         set(replacements))
                        for command in (c for c in selected["commands"] if c["kind"] == "host"):
                            self.assertTrue(any("tests/retired.lua -> retirement:" in r
                                                for r in command["reasons"]))

    def test_retirement_code_scc_checks_every_path_not_just_kind(self):
        self.retirement_cycle_fixture()
        for path in ("tests/spoof.lua", "tests/fixtures/spoof.lua", "tests/unit/test_spoof.lua"):
            self.put(path, "error('never load')\n")
            self.components["b"]["paths"].append(path)
            for reverse in (False, True):
                with self.subTest(path=path, reverse=reverse):
                    if reverse:
                        self.reverse_retirement_graph_order()
                    reason = "host test needs fixture ownership" if self.runner.host_layer(path) else "classification"
                    # Assert the retirement gate itself checks classification, rather
                    # than relying on the later, independent discovery classification.
                    owners = {p for c in self.components.values() for p in c["paths"]}
                    with self.assertRaisesRegex(self.runner.Blocked, reason):
                        self.runner.validate_retirements(self.root, self.catalog, owners)
                    self.assert_retirement_blocked_all_profiles(reason)
            self.components["b"]["paths"].remove(path)
            self.names.remove(path)

    def test_retirement_rejects_overlapping_mixed_scc_not_only_back_edge_endpoints(self):
        self.retirement_cycle_fixture()
        # A<->B plus A->support->B is ONE SCC, even when DFS first sees A<->B.
        self.components["a"]["dependencies"].append("support.overlap")
        self.components["support.overlap"] = {
            "paths": ["tests/fixtures/overlap.lua"], "dependencies": ["b"], "kind": "support"}
        self.put("tests/fixtures/overlap.lua", "error('never load')\n")
        for reverse in (False, True):
            with self.subTest(reverse=reverse):
                if reverse:
                    self.reverse_retirement_graph_order()
                self.assert_retirement_blocked_all_profiles("cyclic retirement")

    def test_retirement_rejects_host_alias_legacy_and_support_cycles(self):
        replacements = self.retirement_cycle_fixture()
        original = copy.deepcopy(self.catalog)
        cases = (
            ((replacements[0], replacements[1]), (replacements[1], replacements[0])),
            (("support.entry", "fixture.first"), ("fixture.first", "fixture.second"),
             ("fixture.second", "fixture.first")),
            (("support.entry", "support.other"), ("support.other", "support.entry")),
        )
        self.put("tests/fixtures/other.lua", "error('never load')\n")
        for edges in cases:
            self.catalog = copy.deepcopy(original)
            self.components = self.catalog["components"]
            self.components["support.other"] = {
                "paths": ["tests/fixtures/other.lua"], "dependencies": [], "kind": "support"}
            for source, target in edges:
                if target not in self.components[source]["dependencies"]:
                    self.components[source]["dependencies"].append(target)
            for reverse in (False, True):
                with self.subTest(edges=edges, reverse=reverse):
                    if reverse:
                        self.reverse_retirement_graph_order()
                    self.assert_retirement_blocked_all_profiles("cyclic retirement")

    def test_retirement_rejects_every_reachable_self_dependency(self):
        replacements = self.retirement_cycle_fixture()
        for owner in (replacements[0], "a", "b", "support.entry", "validation.host"):
            self.components[owner]["dependencies"].append(owner)
            for reverse in (False, True):
                with self.subTest(owner=owner, reverse=reverse):
                    if reverse:
                        self.reverse_retirement_graph_order()
                    self.assert_retirement_blocked_all_profiles("cyclic retirement")
            self.components[owner]["dependencies"].remove(owner)

    def test_retirement_historical_blockers_survive_code_scc_side_branches_without_reads(self):
        replacements = self.retirement_cycle_fixture()
        original = copy.deepcopy(self.catalog)
        for path in self.runner.HISTORICAL_BLOCKERS:
            self.put(path, "historical content must never be read\n")
            for source in (replacements[0], "support.entry", "b"):
                self.catalog = copy.deepcopy(original)
                self.components = self.catalog["components"]
                self.components["historical"] = {
                    "paths": [path], "dependencies": [], "kind": "historical_snapshot"}
                self.components[source]["dependencies"].append("historical")
                for reverse in (False, True):
                    with self.subTest(path=path, source=source, reverse=reverse):
                        if reverse:
                            self.reverse_retirement_graph_order()
                        with mock.patch.object(self.runner, "input_stream",
                                               wraps=self.runner.input_stream) as stream:
                            self.assert_retirement_blocked_all_profiles("blocked/chained retirement")
                            self.assertNotIn(mock.call(self.root / path), stream.call_args_list)
            self.names.remove(path)

    def test_retirement_chained_blockers_survive_direct_intermediate_and_code_scc_branches(self):
        replacements = self.retirement_cycle_fixture()
        original = copy.deepcopy(self.catalog)
        for source in (replacements[0], "support.entry", "b"):
            self.catalog = copy.deepcopy(original)
            self.components = self.catalog["components"]
            # First retirement must diagnose the reached chain before the later rule's
            # ordinary retired-source/owner collision check; neither path is opened.
            chained = "tests/chained.lua"
            self.components["chained"] = {"paths": [chained], "dependencies": [], "kind": "fixture"}
            self.catalog["retirements"][chained] = copy.deepcopy(
                self.catalog["retirements"]["tests/retired.lua"])
            self.components[source]["dependencies"].append("chained")
            for reverse in (False, True):
                with self.subTest(source=source, reverse=reverse):
                    if reverse:
                        self.reverse_retirement_graph_order()
                    with mock.patch.object(self.runner, "input_stream",
                                           wraps=self.runner.input_stream) as stream:
                        self.assert_retirement_blocked_all_profiles("blocked/chained retirement")
                        self.assertNotIn(mock.call(self.root / chained), stream.call_args_list)

    def test_retirement_shared_diamond_cannot_skip_historical_side_branch(self):
        replacements = self.retirement_cycle_fixture()
        path = "tests/interface_metadata.py"
        self.put(path, "historical content must never be read\n")
        self.components["historical"] = {
            "paths": [path], "dependencies": [], "kind": "historical_snapshot"}
        for name in ("left", "right"):
            support_path = "tests/fixtures/" + name + ".lua"
            self.put(support_path, "error('never load')\n")
            self.components["support." + name] = {
                "paths": [support_path], "dependencies": ["support.entry"], "kind": "support"}
        self.components["support.entry"]["dependencies"].append("historical")
        self.components[replacements[0]]["dependencies"].extend(["support.left", "support.right"])
        for reverse in (False, True):
            with self.subTest(reverse=reverse):
                if reverse:
                    self.reverse_retirement_graph_order()
                with mock.patch.object(self.runner, "input_stream", wraps=self.runner.input_stream) as stream:
                    self.assert_retirement_blocked_all_profiles("blocked/chained retirement")
                    self.assertNotIn(mock.call(self.root / path), stream.call_args_list)

    def test_retirement_scc_traversal_is_iterative_beyond_recursion_limit(self):
        self.retirement_cycle_fixture()
        count = sys.getrecursionlimit() + 10
        self.components["b"]["dependencies"].append("deep.0")
        for index in range(count):
            path = "CraftArmy/Deep" + str(index) + ".lua"
            self.put(path, "error('never load')\n")
            self.components["deep." + str(index)] = {
                "paths": [path], "dependencies": ["deep." + str(index + 1)] if index + 1 < count else ["a"],
                "kind": "code"}
        selected = self.plan("unit", ["tests/retired.lua"])
        self.assertEqual(selected["execution_status"], "READY", selected)

    def test_support_is_exact_nonrunnable_lua_with_dependent_selection_and_parse(self):
        path = "tests/fixtures/helper.lua"
        self.put(path, "error('support must not be executed during discovery')\n")
        self.components["support"] = {"paths": [path], "dependencies": [], "kind": "support"}
        self.components["fixture.first"]["dependencies"].append("support")
        selected = self.plan(hints=[path])
        self.assertEqual(selected["execution_status"], "READY", selected)
        self.assertIn(path, selected["lua_paths"])
        self.assertIn("parse:" + path, [c["id"] for c in selected["commands"]])
        self.assertFalse(any(c["path"] == path for c in selected["commands"]))
        self.assertEqual([c["path"] for c in selected["commands"] if c["kind"] == "legacy_integration"],
                         ["tests/first.lua", "tests/second.lua"])
        self.assertEqual(self.plan("unit")["execution_status"], "EMPTY")
        self.names.remove(path)
        self.assert_plan_blocked_before_children()

    def test_support_cannot_relabel_runnable_or_arbitrary_inputs(self):
        for path in ("tests/first.lua", "tests/unit/test_hidden.lua", "tests/helpers/hidden.lua",
                     "CraftArmy/A.lua", "tests/fixtures/bad-name.lua", "tests/fixtures/hidden.py",
                     "tests/run_profile.lua", "tests/vendor/luaunit/luaunit.lua", "AGENTS.md"):
            with self.subTest(path=path):
                original = copy.deepcopy(self.catalog)
                for component in self.components.values():
                    if path in component["paths"]:
                        component["kind"] = "support"
                        break
                else:
                    self.components["hidden"] = {"paths": [path], "dependencies": [], "kind": "support"}
                self.assert_plan_blocked_before_children()
                self.catalog = original
                self.components = self.catalog["components"]

    def test_retired_hint_and_staged_deletion_seed_all_replacements_and_dependents(self):
        replacements = self.retirement_fixture()
        dependent = "tests/unit/test_dependent.lua"
        self.put(dependent, "error('not executed')\n")
        self.components["host.dependent"] = {"paths": [dependent], "dependencies": [replacements[0], "validation.host"], "kind": "fixture"}
        hinted = self.plan(hints=["tests/retired.lua"])
        self.assertEqual(hinted["execution_status"], "READY", hinted)
        hosts = [c for c in hinted["commands"] if c["kind"] == "host"]
        self.assertEqual({c["component"] for c in hosts}, set(replacements + ["host.dependent"]))
        for command in hosts:
            self.assertTrue(any("tests/retired.lua -> retirement:docs/coverage.md#coverage-map" in r for r in command["reasons"]))
        self.assertEqual(hinted["retirements"], [{"path": "tests/retired.lua", **self.catalog["retirements"]["tests/retired.lua"]}])
        self.changed_inventory(staged=b"tests/retired.lua\0")
        automatic = self.plan()
        for field in ("commands", "changes", "retirements", "execution_status"):
            self.assertEqual(hinted[field], automatic[field])
        self.assertEqual(len([c for c in self.plan("unit")["commands"] if c["kind"] == "host"]), 3)
        self.assertEqual(len([c for c in self.plan("integration")["commands"] if c["kind"] == "host"]), 1)
        self.assertEqual(len([c for c in self.plan("full")["commands"] if c["kind"] == "host"]), 4)

    def test_retirement_does_not_relax_ordinary_missing_inputs(self):
        self.retirement_fixture()
        self.names.remove("CraftArmy/A.lua")
        selected = self.plan(hints=["tests/retired.lua"])
        self.assertEqual(selected["execution_status"], "BLOCKED")
        self.assertIn("missing mapped input", selected["reasons"][0])

    def test_retirement_schema_fields_replacements_and_source_collisions_fail_closed(self):
        replacements = self.retirement_fixture()
        original = copy.deepcopy(self.catalog)
        changes = (
            lambda c: c.update(schema_version=1),
            lambda c: c.update(retirements=[]),
            lambda c: c.pop("retirements"),
            lambda c: c.update(extra=True),
            lambda c: c["retirements"]["tests/retired.lua"].update(extra=True),
            lambda c: c["retirements"]["tests/retired.lua"].update(replacements=[]),
            lambda c: c["retirements"]["tests/retired.lua"].update(replacements=[replacements[0]] * 2),
            lambda c: c["retirements"]["tests/retired.lua"].update(replacements=["missing"]),
            lambda c: c["retirements"]["tests/retired.lua"].update(replacements=["validation.host"]),
            lambda c: c["retirements"]["tests/retired.lua"].update(replacements=["fixture.first"]),
            lambda c: c["components"][replacements[0]].update(paths=["tests/retired.lua"]),
            lambda c: c["components"][replacements[0]].update(dependencies=["missing"]),
            lambda c: c["components"][replacements[0]].update(dependencies=[replacements[0], "validation.host"]),
            lambda c: c["components"][replacements[0]].update(dependencies=["b", "validation.host"]),
        )
        for change in changes:
            self.catalog = copy.deepcopy(original)
            self.components = self.catalog["components"]
            change(self.catalog)
            with self.subTest(catalog=self.catalog):
                self.assert_plan_blocked_before_children()
        self.catalog, self.components = original, original["components"]
        self.put("tests/retired.lua", "-- source present\n")
        self.assert_plan_blocked_before_children()
        (self.root / "tests/retired.lua").unlink()
        self.names.remove("tests/retired.lua")
        replacement = self.components[replacements[0]]["paths"][0]
        (self.root / replacement).unlink()
        self.assert_plan_blocked_before_children()

    def test_retired_path_safety_and_historical_escape_are_not_overridable(self):
        self.retirement_fixture()
        rule = self.catalog["retirements"]["tests/retired.lua"]
        for path in ("../retired.lua", "/retired.lua", "tests/./retired.lua", "tests//retired.lua",
                     "tests/run_profile.lua", "tests/unit/test_retired.lua", "tests/vendor/retired.lua",
                     "AGENTS.md", "tests/interface_metadata.py", "tools/check_dashboard.py",
                     "artifacts/retired.lua", "tests/retired.py", "tests/first.lua"):
            self.catalog["retirements"] = {path: rule}
            with self.subTest(path=path):
                self.assert_plan_blocked_before_children()
        self.catalog["retirements"] = {"tests/retired.lua": rule}
        self.components["historical"] = {"paths": ["tests/interface_metadata.py"], "dependencies": [], "kind": "historical_snapshot"}
        self.put("tests/interface_metadata.py", "raise AssertionError('never execute')\n")
        self.components[rule["replacements"][0]]["dependencies"].append("historical")
        self.assert_plan_blocked_before_children()

    def test_retirement_evidence_requires_safe_existing_anchor_no_links_or_private_reads(self):
        self.retirement_fixture()
        rule = self.catalog["retirements"]["tests/retired.lua"]
        for evidence in (None, "docs/coverage.md", "docs/coverage.md#missing", "docs/missing.md#coverage-map",
                         "docs/../coverage.md#coverage-map", "docs/coverage.md#coverage-map#x",
                         "AGENTS.md#coverage-map", "artifacts/private.md#coverage-map", "docs/.env#coverage-map"):
            rule["evidence"] = evidence
            with self.subTest(evidence=evidence):
                self.assert_plan_blocked_before_children()
        rule["evidence"] = "docs/coverage.md#coverage-map"
        evidence_path = self.root / "docs/coverage.md"
        evidence_path.unlink()
        evidence_path.symlink_to(self.root / "unavailable")
        with mock.patch.object(self.runner, "input_stream", wraps=self.runner.input_stream) as stream:
            self.assert_plan_blocked_before_children()
            self.assertNotIn(mock.call(evidence_path), stream.call_args_list)
        evidence_path.unlink()
        evidence_path.write_text("# Coverage map\n")
        self.assertEqual(self.plan("unit")["execution_status"], "READY")
        source = self.root / "tests/retired.lua"
        source.symlink_to(self.root / "unavailable")
        self.assert_plan_blocked_before_children()

    def test_schema2_roundtrip_duplicate_retirement_keys_and_actual_retirement_is_exact(self):
        self.retirement_fixture()
        self.put(self.runner.CATALOG, json.dumps(self.catalog))
        self.assertEqual(self.runner.load_catalog(self.root), self.catalog)
        content = json.dumps(self.catalog).replace('"retirements": {', '"retirements": {}, "retirements": {', 1)
        (self.root / self.runner.CATALOG).write_text(content)
        with self.assertRaisesRegex(self.runner.Blocked, "duplicate catalog key"):
            self.runner.load_catalog(self.root)
        actual = self.runner.load_catalog(SCRIPT.parent.parent)
        self.assertEqual(actual["schema_version"], 2)
        self.assertEqual(actual["retirements"], {
            "tests/native_viewport.lua": {
                "replacements": NATIVE_REPLACEMENTS,
                "evidence": "docs/references/test-categorisation.md#native-viewport-owner-retirement"},
            "tests/cooking_enchant.lua": {
                "replacements": ["unit.capabilities", "unit.enchants", "integration.cooking"],
                "evidence": "docs/references/testing-redesign.md#tr02-coverage-map"},
            "tests/startup_recovery.lua": {
                "replacements": ["unit.startup", "integration.startup", "extended.startup"],
                "evidence": "docs/references/test-categorisation.md#tr06-startup-retirement-mapping"},
            "tests/legacy_ready_scroll.lua": {
                "replacements": ["integration.legacy_scroll_budgets", "integration.legacy_scroll_surfaces",
                                 "integration.legacy_scroll_admission", "integration.legacy_scroll_ownership"],
                "evidence": "docs/references/test-categorisation.md#l01l04-legacy-scroll-replacement"},
            "tests/scroll_performance.lua": {
                "replacements": ["integration.scroll_budgets", "integration.scroll_surfaces",
                                 "integration.scroll_revocation", "integration.scroll_ownership",
                                 "integration.scroll_handoff"],
                "evidence": "docs/references/test-categorisation.md#s01s05-scroll-performance-retirement"},
        })

    def extended_fixture(self):
        self.components["support.ext"] = {"paths": ["tests/fixtures/extended_helper.lua"],
                                          "dependencies": [], "kind": "support"}
        self.components["fixture.ext"] = {"paths": ["tests/extended/test_matrix.lua"],
            "dependencies": ["validation.host", "support.ext"], "kind": "fixture"}
        for owner in ("support.ext", "fixture.ext"):
            self.put(self.components[owner]["paths"][0], "error('planning must never load extended input')\n")
        self.catalog["extended_risks"]["atomicity"]["suites"].append("fixture.ext")

    def test_extended_only_normal_exclusion_static_inclusion_and_schema4_inventories(self):
        self.extended_fixture()
        for profile in self.runner.PROFILES:
            self.system.git.reset_mock()
            selected = self.plan(profile, ["CraftArmy/A.lua"] if profile == "affected" else [])
            self.assertIn(selected["execution_status"], ("READY", "EMPTY"), selected)
            self.assertEqual(selected["schema_version"], 4)
            self.assertEqual(selected["normal_discovered"], 2)
            self.assertEqual(selected["extended_only_discovered"], 1)
            self.assertEqual(selected["historical_discovered"], 0)
            self.assertEqual(selected["discovered"], 3)
            self.assertEqual([e["path"] for e in selected["normal_inventory"]], ["tests/first.lua", "tests/second.lua"])
            self.assertEqual([e["path"] for e in selected["extended_only_inventory"]], ["tests/extended/test_matrix.lua"])
            executed = [e["path"] for e in selected["commands"] if e["kind"] == "host"]
            self.assertEqual(executed, ["tests/extended/test_matrix.lua"] if profile in ("extended", "affected") else [])
            self.assertEqual(selected["extended_approval"]["required"], profile in ("extended", "affected"))
            if profile in ("full", "affected"):
                self.assertIn("parse:tests/extended/test_matrix.lua", [c["id"] for c in selected["commands"]])
            if profile in ("full", "extended", "affected"):
                risk = selected["required_extended"][0]
                self.assertEqual(risk["normal_suites"], ["fixture.second"])
                self.assertEqual(risk["extended_only_suites"], ["fixture.ext"])
                self.assertIn("separately required", risk["coverage"])
        # Default full advertises ALL risks, but cannot turn its normal PASS into E execution.
        full = self.plan("full")
        self.assertFalse(full["extended_approval"]["required"])
        self.assertIsNone(full["extended_approval"]["token"])
        self.assertIn("does not certify", full["extended_approval"]["warning"])
        self.system.git.assert_not_called()  # non-affected displays never query Git

    def test_extended_mandatory_risk_direct_helper_and_tooling_impacts_have_reasons(self):
        self.extended_fixture()
        for path in ("CraftArmy/A.lua", "tests/extended/test_matrix.lua", "tests/fixtures/extended_helper.lua"):
            selected = self.plan(hints=[path])
            ext = next(c for c in selected["commands"] if c["path"] == "tests/extended/test_matrix.lua")
            self.assertTrue(any(path in r and "mandatory-extended:fixture.ext" in r for r in ext["reasons"]))
            self.assertEqual(selected["required_extended"][0]["id"], "atomicity")
        support = self.plan(hints=["tests/fixtures/extended_helper.lua"])
        self.assertFalse(any(c["kind"] == "legacy_integration" for c in support["commands"]))
        tooling = self.plan(hints=["tests/run_profile.lua"])
        self.assertFalse(any(c["kind"] == "legacy_integration" for c in tooling["commands"]))
        self.assertTrue(tooling["extended_approval"]["required"])
        # Triggered NORMAL overlap remains dependency-selected, not a forced unrelated addon batch.
        self.assertEqual([c["path"] for c in self.plan(hints=["CraftArmy/A.lua"])["commands"]
                          if c["kind"] == "legacy_integration"], ["tests/first.lua", "tests/second.lua"])

    def test_extended_orphan_mixed_owner_bad_risk_and_missing_inputs_block_every_profile(self):
        self.extended_fixture()
        original = copy.deepcopy(self.catalog)
        changes = (
            lambda c: c["extended_risks"]["atomicity"].update(suites=["fixture.second"]),
            lambda c: c["extended_risks"]["atomicity"].update(triggers=[]),
            lambda c: c["extended_risks"]["atomicity"].update(triggers=["missing"]),
            lambda c: c["extended_risks"]["atomicity"].update(suites=["a", "fixture.ext"]),
            lambda c: c["extended_risks"]["atomicity"].update(suites=["support.ext", "fixture.ext"]),
            lambda c: c["extended_risks"]["atomicity"].update(suites=["missing"]),
            lambda c: c["components"]["fixture.ext"]["paths"].append("tests/first.lua"),
            lambda c: c["components"]["fixture.ext"]["paths"].append("tests/unit/test_normal.lua"),
            lambda c: c["components"]["fixture.ext"]["paths"].append(".stylua.toml"),
            lambda c: c["components"]["fixture.ext"].update(dependencies=["support.ext"]),
            lambda c: c["components"]["fixture.ext"].update(kind="code"),
        )
        for change in changes:
            self.catalog = copy.deepcopy(original)
            self.components = self.catalog["components"]
            change(self.catalog)
            for profile in self.runner.PROFILES:
                with self.subTest(change=change, profile=profile):
                    self.assertEqual(self.plan(profile)["execution_status"], "BLOCKED")
        self.catalog, self.components = original, original["components"]
        self.names.remove("tests/extended/test_matrix.lua")
        for profile in self.runner.PROFILES:
            self.assertIn("missing mapped input", self.plan(profile)["reasons"][0])

    def test_extended_exact_ascii_no_follow_unowned_and_historical_risk_guards(self):
        self.extended_fixture()
        for path in ("tests/extended/test_bad-name.lua", "tests/extended/test_é.lua", "tests/extended/other.lua",
                     "tests/extended/test_a.py", "tests/extended/../test_a.lua", "tests//extended/test_a.lua",
                     "tests/extended/.env", "artifacts/tests/extended/test_a.lua"):
            self.components["fixture.ext"]["paths"] = [path]
            self.assertEqual(self.plan("unit")["execution_status"], "BLOCKED", path)
        self.components["fixture.ext"]["paths"] = ["tests/extended/test_matrix.lua"]
        self.put("tests/extended/test_unowned.lua", "error('unowned')\n")
        self.assertEqual(self.plan("full")["execution_status"], "BLOCKED")
        self.names.remove("tests/extended/test_unowned.lua")
        ext = self.root / "tests/extended/test_matrix.lua"
        ext.unlink(); ext.symlink_to(self.root / "private-never-read")
        for profile in self.runner.PROFILES:
            self.assertEqual(self.plan(profile)["execution_status"], "BLOCKED")
        ext.unlink(); ext.write_text("error('not loaded')\n")
        self.components["historical"] = {"paths": ["tests/interface_metadata.py"],
                                         "dependencies": [], "kind": "historical_snapshot"}
        self.put("tests/interface_metadata.py", "raise AssertionError('never import')\n")
        self.catalog["extended_risks"]["atomicity"]["suites"].append("historical")
        self.assertIn("risk suite must be runnable", self.plan("full")["reasons"][0])

    def test_extended_mixed_retirement_preserves_normal_and_seeds_every_risk_replacement(self):
        normal = self.retirement_fixture()
        self.extended_fixture()
        rule = self.catalog["retirements"]["tests/retired.lua"]
        rule["replacements"].append("fixture.ext")
        hinted = self.plan(hints=["tests/retired.lua"])
        hosts = [c for c in hinted["commands"] if c["kind"] == "host"]
        self.assertEqual({c["component"] for c in hosts}, set(normal + ["fixture.ext"]))
        for c in hosts:
            self.assertTrue(any("tests/retired.lua -> retirement:" in r for r in c["reasons"]))
        self.assertTrue(hinted["extended_approval"]["required"])
        self.assertEqual(hinted["required_extended"][0]["extended_only_suites"], ["fixture.ext"])
        self.changed_inventory(staged=b"tests/retired.lua\0")
        automatic = self.plan()
        for key in ("commands", "retirements", "required_extended", "extended_approval"):
            self.assertEqual(automatic[key], hinted[key])
        rule["replacements"] = ["fixture.ext"]
        self.assertIn("normal host replacement", self.plan("unit")["reasons"][0])
        rule["replacements"] = [normal[0], "fixture.ext"]
        self.components["fixture.ext"]["dependencies"].append("fixture.ext")
        self.assertIn("cyclic retirement", self.plan("unit")["reasons"][0])

    def test_schema4_live_catalog_membership_inventory_and_gate_scope_are_exact(self):
        root = SCRIPT.parent.parent
        system = mock.Mock(); system.git.return_value = b""
        # S01–S05 retain five normal hosts/support; the whole original owner is retired.
        for profile, count in (("full", 174), ("integration", 53), ("unit", 8), ("extended", 61)):
            selected = self.runner.plan(root, profile, _system=system)
            self.assertEqual(len(selected["commands"]), count)
            self.assertEqual(selected["schema_version"], 4)
            self.assertEqual((selected["discovered"], selected["normal_discovered"],
                                      selected["extended_only_discovered"], selected["historical_discovered"]), (69, 63, 3, 3))
            self.assertEqual([e["component"] for e in selected["extended_only_inventory"]],
                             ["extended.core_oversized", "extended.core_validation", "extended.startup"])
            self.assertEqual(len(selected["normal_inventory"]), 63)
            # Static Lua inventory includes the new host in every profile.
            self.assertEqual(len(selected["lua_paths"]), 107)
            approval = selected["extended_approval"]
            self.assertEqual(approval["required"], profile == "extended")
            self.assertIn("UNKNOWN", approval["estimate"])
            scope = {"profile": profile, "catalog_sha256": selected["catalog_sha256"],
                     "commands": [{"id": e["id"], "requested_argv": e["requested_argv"]} for e in selected["commands"]]}
            self.assertEqual(approval["scope"], scope)
            expected = hashlib.sha256((json.dumps(scope, indent=2, sort_keys=True, ensure_ascii=True) + "\n").encode()).hexdigest()
            self.assertEqual(approval["token"], expected if profile == "extended" else None)
            if profile in ("full", "extended"):
                self.assertEqual(len(selected["required_extended"]), 8)
                for risk in selected["required_extended"]:
                    self.assertEqual(risk["extended_only_suites"], ["extended.startup"] if risk["id"] in
                                     ("display_ownership", "collection_continuity") else
                                      ["extended.core_validation", "extended.core_oversized"] if risk["id"] == "saved_data" else [])
                    self.assertEqual(risk["normal_suites"], [s for s in risk["suites"]
                                      if s not in ("extended.startup", "extended.core_validation", "extended.core_oversized")])
        system.git.assert_not_called()

    def test_startup_replacement_owners_edges_and_retirement_are_current(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        self.assertEqual(components["support.startup_dashboard"], {
            "paths": ["tests/fixtures/startup_dashboard.lua"], "dependencies": [
                "support.cooking", "ca.core", "ca.storage", "ca.data", "ca.knowledge", "ca.collectors",
                "ca.details", "ca.viewmodel", "ca.dashboard"], "kind": "support"})
        self.assertEqual(components["integration.startup"], {
            "paths": ["tests/integration/test_startup_recovery.lua"],
            "dependencies": ["validation.host", "support.startup_dashboard", "support.cooking"], "kind": "fixture"})
        self.assertEqual(components["extended.startup"], {
            "paths": ["tests/extended/test_startup_recovery.lua"],
            "dependencies": ["validation.host", "support.startup_dashboard", "support.cooking"], "kind": "fixture"})
        self.assertTrue((root / "tests/extended/test_startup_recovery.lua").is_file())
        self.assertEqual(catalog["retirements"]["tests/startup_recovery.lua"], {
            "replacements": ["unit.startup", "integration.startup", "extended.startup"],
            "evidence": "docs/references/test-categorisation.md#tr06-startup-retirement-mapping"})
        self.assertNotIn("fixture.startup", components)
        self.assertFalse((root / "tests/startup_recovery.lua").exists())
        system = mock.Mock(); system.git.return_value = b""
        for hint in ("tests/fixtures/startup_dashboard.lua", "tests/integration/test_startup_recovery.lua"):
            selected = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertEqual(selected["execution_status"], "READY", selected)
            shared = hint == "tests/fixtures/startup_dashboard.lua"
            self.assertEqual([c["component"] for c in selected["commands"] if c["kind"] == "host"],
                             ["extended.startup", "integration.startup"] if shared else ["integration.startup"])
            self.assertEqual(selected["extended_approval"]["required"], shared)
            self.assertFalse(any(c["kind"] == "legacy_integration" for c in selected["commands"]))
        helper = self.runner.plan(root, "affected", ["tests/fixtures/cooking_enchant.lua"], _system=system)
        self.assertTrue({"integration.cooking", "integration.startup", "unit.capabilities", "unit.enchants"} <=
                         {c["component"] for c in helper["commands"] if c["kind"] == "host"})

    def test_retired_startup_hint_and_deleted_inventory_select_all_replacements_and_gate(self):
        root = SCRIPT.parent.parent
        retired = "tests/startup_recovery.lua"
        evidence = "docs/references/test-categorisation.md#tr06-startup-retirement-mapping"
        replacements = {
            "unit.startup": "tests/unit/test_startup_recovery.lua",
            "integration.startup": "tests/integration/test_startup_recovery.lua",
            "extended.startup": "tests/extended/test_startup_recovery.lua",
        }
        self.assertFalse((root / retired).exists())
        changed = (retired + "\0").encode()
        scenarios = (
            ("hint", (b"", b"", b""), (retired,)),
            ("staged-deletion", (changed, b"", b""), ()),
            ("unstaged-deletion", (b"", changed, b""), ()),
            ("staged-and-unstaged-deletion", (changed, changed, b""), ()),
        )
        original = self.runner.input_stream
        def safe(path):
            self.assertNotEqual(path.relative_to(root).as_posix(), retired)
            return original(path)
        with mock.patch.object(self.runner, "input_stream", side_effect=safe):
            for name, inventory, hints in scenarios:
                with self.subTest(inventory=name):
                    system = mock.Mock()
                    system.git.side_effect = inventory  # Synthetic Git inventories, no repository mutation.
                    selected = self.runner.plan(root, "affected", hints, _system=system)
                    self.assertEqual(selected["execution_status"], "READY", selected)
                    self.assertEqual(selected["changes"], [retired])
                    self.assertEqual(len(system.git.call_args_list), 3)
                    hosts = [c for c in selected["commands"] if c["kind"] == "host"]
                    self.assertEqual({c["component"]: c["path"] for c in hosts}, replacements)
                    for host in hosts:
                        self.assertTrue(any(retired + " -> retirement:" + evidence in reason
                                            and "dependent:" + host["component"] in reason
                                            for reason in host["reasons"]))
                    extended = next(c for c in hosts if c["component"] == "extended.startup")
                    self.assertTrue(any("mandatory-extended:extended.startup" in reason
                                        for reason in extended["reasons"]))
                    self.assertFalse(any(c["path"] == retired for c in selected["commands"]))
                    self.assertNotIn(retired, selected["lua_paths"])
                    manifest = tuple((c["id"], tuple(c["requested_argv"])) for c in selected["commands"])
                    approval = selected["extended_approval"]
                    self.assertTrue(approval["required"])
                    self.assertEqual(approval, self.runner.extended_approval(
                        root, "affected", selected["catalog_sha256"], manifest))
                    self.assertEqual(approval["scope"]["commands"], [
                        {"id": c["id"], "requested_argv": c["requested_argv"]} for c in selected["commands"]])
                    just_e = ((extended["id"], tuple(extended["requested_argv"])),)
                    self.assertNotEqual(approval["token"], self.runner.extended_approval(
                        root, "affected", selected["catalog_sha256"], just_e)["token"])
            for profile in ("full", "integration"):
                selected = self.runner.plan(root, profile, [retired])
                self.assertEqual(selected["execution_status"], "READY", selected)
                self.assertFalse(any(c["path"] in (retired, replacements["extended.startup"])
                                     for c in selected["commands"]))
                if profile == "full":
                    self.assertIn("parse:" + replacements["extended.startup"],
                                  [c["id"] for c in selected["commands"]])
                self.assertFalse(selected["extended_approval"]["required"])

    def test_startup_interim_normal_qualification_selection_is_exact_and_not_full_gate(self):
        root = SCRIPT.parent.parent
        selected = self.runner.plan(root, "integration")
        self.assertEqual(len(selected["commands"]), 53)
        hosts = [c for c in selected["commands"] if c["kind"] == "host"]
        self.assertEqual([c["requested_argv"] for c in hosts], [
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_cooking_enchant.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_core_oversized.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_core_validation.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_dashboard_cleanup.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_dashboard_native_ui.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_dashboard_redraw.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_dashboard_scroll_queue.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_embedded_native_seed.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_knowledge_lifecycle.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_knowledge_storage.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_legacy_scroll_admission.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_legacy_scroll_budgets.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_legacy_scroll_ownership.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_legacy_scroll_surfaces.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_native_collection.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_native_containment.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_native_input.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_native_lifecycle.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_native_movement.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_native_publication.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_native_qualification.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_native_repair.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_native_scheduling.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_native_surfaces.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_native_tool_letters.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_ready_scrolling.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_scroll_budgets.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_scroll_handoff.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_scroll_ownership.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_scroll_revocation.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_scroll_surfaces.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_startup_recovery.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_storage_batch.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_storage_migration.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_storage_ownership.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_storage_reentry.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_viewport_fixtures.lua"],
            ["lua5.1", "tests/run_profile.lua", "tests/integration/test_viewport_runtime.lua"]])
        self.assertTrue(all(c["layer"] == "integration" and c["reasons"] == ["profile:integration"] for c in hosts))
        manifest = tuple((c["id"], tuple(c["requested_argv"])) for c in hosts)
        approval = self.runner.extended_approval(root, "integration", selected["catalog_sha256"], manifest)
        self.assertFalse(approval["required"])
        self.assertFalse(any(c["layer"] == "extended" for c in selected["commands"]))
        self.assertGreater(len(selected["commands"]), len(hosts))  # Interim receipt cannot certify omitted gates.

    def test_core_validation_dependencies_risk_and_normal_extended_safety(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        self.assertEqual(components["support.core_validation"], {
            "paths": ["tests/fixtures/core_validation.lua"],
            "dependencies": ["ca.core", "ca.storage"], "kind": "support"})
        for layer in ("unit", "integration", "extended"):
            self.assertEqual(components[layer + ".core_validation"], {
                "paths": ["tests/" + layer + "/test_core_validation.lua"],
                "dependencies": ["validation.host", "support.core_validation"] +
                                (["support.cooking"] if layer in ("unit", "integration") else []) +
                                 (["ca.data", "ca.viewmodel", "ca.knowledge", "ca.collectors",
                                   "ca.dashboard", "ca.commands"] if layer == "integration" else []),
                "kind": "fixture"})
        self.assertNotIn("support.core_validation", components["fixture.dashboard"]["dependencies"])
        self.assertEqual(catalog["extended_risks"]["saved_data"]["suites"], [
            "fixture.dashboard", "fixture.cache", "fixture.expansion", "fixture.gathering",
            "unit.core_validation", "integration.core_validation", "extended.core_validation",
            "unit.core_oversized", "integration.core_oversized", "extended.core_oversized",
            "integration.storage_ownership", "unit.frame_batch", "integration.storage_batch", "integration.storage_migration",
            "integration.storage_reentry", "integration.dashboard_redraw", "integration.dashboard_scroll_queue", "integration.dashboard_native_ui", "integration.dashboard_cleanup",
            "integration.knowledge_lifecycle", "integration.knowledge_storage", "integration.embedded_native_seed"])
        system = mock.Mock(); system.git.return_value = b""
        path = "tests/extended/test_core_validation.lua"
        for profile in ("full", "unit", "integration"):
            selected = self.runner.plan(root, profile, _system=system)
            self.assertFalse(any(c["kind"] == "host" and c["path"] == path
                                 for c in selected["commands"]))
            self.assertFalse(selected["extended_approval"]["required"])
            if profile in ("full", "integration"):
                normal = next(c for c in selected["commands"]
                              if c.get("component") == "integration.core_validation")
                self.assertEqual(normal["layer"], "integration")
                self.assertEqual(normal["requested_argv"], [
                    "lua5.1", "tests/run_profile.lua", "tests/integration/test_core_validation.lua"])
            if profile == "full":
                self.assertIn("parse:" + path, [c["id"] for c in selected["commands"]])
        for hint in ("tests/fixtures/core_validation.lua", path,
                     "tests/unit/test_core_validation.lua",
                     "tests/integration/test_core_validation.lua", "CraftArmy/Core.lua",
                     "CraftArmy/Storage.lua", "tests/fixtures/cooking_enchant.lua"):
            with self.subTest(hint=hint):
                selected = self.runner.plan(root, "affected", [hint], _system=system)
                hosts = [c for c in selected["commands"]
                         if c.get("component") == "extended.core_validation"]
                self.assertEqual(len(hosts), 1)
                self.assertEqual(hosts[0]["requested_argv"],
                                 ["lua5.1", "tests/run_profile.lua", path])
                self.assertTrue(any("mandatory-extended:extended.core_validation" in reason
                                    for reason in hosts[0]["reasons"]))
                self.assertTrue(selected["extended_approval"]["required"])
                if hint == "tests/fixtures/core_validation.lua":
                    selected_owners = {c.get("component") for c in selected["commands"]}
                    self.assertTrue({"unit.core_validation",
                                     "integration.core_validation", "extended.core_validation"} <= selected_owners)
                    self.assertNotIn("fixture.dashboard", selected_owners)
        # Actual view/Commands pipeline dependencies belong to integration, not
        # primitive Core units. Isolate each hint from the live tree's other edits.
        for hint, component in (("CraftArmy/Data.lua", "ca.data"),
                                 ("CraftArmy/ViewModel.lua", "ca.viewmodel"),
                                 ("CraftArmy/Knowledge.lua", "ca.knowledge"),
                                 ("CraftArmy/Collectors.lua", "ca.collectors"),
                                 ("CraftArmy/Dashboard.lua", "ca.dashboard"),
                                 ("CraftArmy/Commands.lua", "ca.commands")):
            with self.subTest(hint=hint):
                selected = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(selected["changes"], [hint])
                self.assertEqual(selected["execution_status"], "READY", selected)
                hosts = {c["component"]: c for c in selected["commands"] if c["kind"] == "host"}
                integration = hosts["integration.core_validation"]
                self.assertEqual(integration["requested_argv"], [
                    "lua5.1", "tests/run_profile.lua", "tests/integration/test_core_validation.lua"])
                self.assertIn(hint + " -> " + component + " -> dependent:integration.core_validation",
                              integration["reasons"])
                self.assertFalse({"unit.core_validation", "unit.core_oversized"} & hosts.keys())
                self.assertIn("saved_data", {r["id"] for r in selected["required_extended"]})
                self.assertTrue(selected["extended_approval"]["required"])
                for owner in ("extended.core_validation", "extended.core_oversized", "extended.startup"):
                    self.assertTrue(any("mandatory-extended:" + owner in reason
                                        for reason in hosts[owner]["reasons"]))
        # Commands genuinely consumes SelfTests, so its new direct integration
        # consumer is selected transitively. No artificial SelfTests edge/retirement.
        self.assertNotIn("ca.selftests", components["integration.core_validation"]["dependencies"])
        self.assertIn("ca.selftests", components["ca.commands"]["dependencies"])
        system.git.side_effect = lambda _root, *args: (
            b"CraftArmy/SelfTests.lua\0" if args[0] == "diff" else b"")
        selected = self.runner.plan(root, "affected", _system=system)
        self.assertEqual(selected["changes"], ["CraftArmy/SelfTests.lua"])
        self.assertEqual(selected["execution_status"], "READY", selected)
        selected_owners = {c.get("component") for c in selected["commands"]}
        self.assertIn("fixture.dashboard", selected_owners)
        self.assertTrue({"extended.core_validation", "extended.core_oversized",
                         "extended.startup"} <= selected_owners)
        self.assertIn("integration.core_validation", selected_owners)
        self.assertFalse({"unit.core_validation", "unit.core_oversized"} & selected_owners)
        integration = next(c for c in selected["commands"]
                           if c.get("component") == "integration.core_validation")
        self.assertIn(
            "CraftArmy/SelfTests.lua -> ca.selftests -> dependent:integration.core_validation",
            integration["reasons"])
        self.assertTrue(selected["extended_approval"]["required"])
        for owner in ("extended.core_validation", "extended.core_oversized", "extended.startup"):
            command = next(c for c in selected["commands"] if c.get("component") == owner)
            self.assertTrue(any("mandatory-extended:" + owner in reason
                                for reason in command["reasons"]))
        self.assertNotIn("tests/dashboard.lua", catalog["retirements"])
        dashboard = next(c for c in selected["commands"] if c.get("component") == "fixture.dashboard")
        self.assertEqual(dashboard["requested_argv"], ["lua5.1", "tests/dashboard.lua"])

    def test_frame_and_storage_batch_dependencies_profiles_and_risks(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        paths = {"unit.frame_batch": "tests/unit/test_frame_batch.lua",
                 "integration.storage_batch": "tests/integration/test_storage_batch.lua"}
        for owner, path in paths.items():
            self.assertEqual(components[owner], {
                "paths": [path], "kind": "fixture",
                "dependencies": ["validation.host", "support.core_validation", "support.cooking"] +
                    (["support.viewport_runtime", "support.viewport_widgets", "support.viewport_accounts",
                      "ca.commands"] if owner == "integration.storage_batch" else [])})
            risks = ["saved_data"] + (["display_ownership", "collection_continuity"]
                                     if owner == "integration.storage_batch" else [])
            for risk in risks:
                self.assertIn(owner, catalog["extended_risks"][risk]["triggers"])
                self.assertIn(owner, catalog["extended_risks"][risk]["suites"])
            self.assertNotIn(path, catalog["retirements"])
        # Commands really depends on SelfTests; do not fake a direct host edge or load
        # the embedded registrations incidentally to obtain this selection.
        self.assertIn("ca.selftests", components["ca.commands"]["dependencies"])
        self.assertNotIn("ca.selftests", components["integration.storage_batch"]["dependencies"])
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("unit", "integration", "full", "extended"):
            selected = self.runner.plan(root, profile, _system=system)
            hosts = {c["component"]: c for c in selected["commands"] if c["kind"] == "host"}
            expected = set(paths) if profile in ("full", "extended") else {
                owner for owner in paths if owner.startswith(profile + ".")}
            self.assertEqual(set(paths) & hosts.keys(), expected)
            for owner in expected:
                self.assertEqual(hosts[owner]["requested_argv"],
                                 ["lua5.1", "tests/run_profile.lua", paths[owner]])
            self.assertEqual(selected["extended_approval"]["required"], profile == "extended")
        hints = [
            (paths["unit.frame_batch"], {"unit.frame_batch"}, {"extended.core_validation", "extended.core_oversized"}),
            (paths["integration.storage_batch"], {"integration.storage_batch"},
             {"extended.core_validation", "extended.core_oversized", "extended.startup"}),
            ("tests/fixtures/core_validation.lua", set(paths),
             {"extended.core_validation", "extended.core_oversized", "extended.startup"}),
            ("tests/fixtures/viewport_accounts.lua", {"integration.storage_batch"}, {"extended.startup"}),
            ("CraftArmy/Storage.lua", set(paths),
             {"extended.core_validation", "extended.core_oversized", "extended.startup"}),
            ("CraftArmy/Commands.lua", {"integration.storage_batch"},
             {"extended.core_validation", "extended.core_oversized", "extended.startup"}),
            ("CraftArmy/SelfTests.lua", {"integration.storage_batch"},
             {"extended.core_validation", "extended.core_oversized", "extended.startup"}),
        ]
        for hint, expected, mandatory in hints:
            with self.subTest(hint=hint):
                selected = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                self.assertEqual(selected["changes"], [hint])
                hosts = {c["component"]: c for c in selected["commands"] if c["kind"] == "host"}
                self.assertEqual(set(paths) & hosts.keys(), expected)
                self.assertTrue(selected["extended_approval"]["required"])
                for owner in mandatory:
                    self.assertTrue(any("mandatory-extended:" + owner in reason for reason in hosts[owner]["reasons"]))
        self.assertTrue((root / "tests/dashboard.lua").is_file())
        self.assertNotIn("tests/dashboard.lua", catalog["retirements"])

    def test_storage_migration_real_dependencies_profiles_fanout_and_saved_data(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        owner = "integration.storage_migration"
        path = "tests/integration/test_storage_migration.lua"
        self.assertEqual(catalog["components"][owner], {
            "paths": [path], "kind": "fixture",
            "dependencies": ["validation.host", "support.core_validation", "support.cooking",
                             "support.viewport_accounts", "ca.viewmodel"]})
        risk = catalog["extended_risks"]["saved_data"]
        self.assertIn(owner, risk["triggers"])
        self.assertIn(owner, risk["suites"])
        self.assertNotIn(path, catalog["retirements"])
        self.assertNotIn("tests/dashboard.lua", catalog["retirements"])
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("unit", "integration", "full", "extended"):
            selected = self.runner.plan(root, profile, _system=system)
            hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
            self.assertEqual(owner in hosts, profile != "unit")
            if owner in hosts:
                self.assertEqual(hosts[owner]["layer"], "integration")
                self.assertEqual(hosts[owner]["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
            self.assertEqual(selected["extended_approval"]["required"], profile == "extended")
        for hint, component in (
                (path, owner),
                ("tests/fixtures/core_validation.lua", "support.core_validation"),
                ("tests/fixtures/cooking_enchant.lua", "support.cooking"),
                ("tests/fixtures/viewport_accounts.lua", "support.viewport_accounts"),
                ("CraftArmy/Core.lua", "ca.core"), ("CraftArmy/Storage.lua", "ca.storage"),
                ("CraftArmy/Data.lua", "ca.data"), ("CraftArmy/Knowledge.lua", "ca.knowledge"),
                ("CraftArmy/Collectors.lua", "ca.collectors"), ("CraftArmy/ViewModel.lua", "ca.viewmodel")):
            with self.subTest(hint=hint):
                selected = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
                self.assertIn(owner, hosts)
                expected = hint + " -> " + component + " -> dependent:" + owner
                self.assertIn(expected, hosts[owner]["reasons"])
                self.assertTrue(selected["extended_approval"]["required"])
        selected = self.runner.plan(root, "affected", [path], _system=system)
        self.assertEqual(selected["changes"], [path])
        hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
        self.assertEqual(set(hosts), {owner, "extended.core_validation", "extended.core_oversized"})
        self.assertEqual(next(r["suites"] for r in selected["required_extended"] if r["id"] == "saved_data"),
                         risk["suites"])
        for extended in ("extended.core_validation", "extended.core_oversized"):
            self.assertTrue(any("mandatory-extended:" + extended in reason for reason in hosts[extended]["reasons"]))
        # Source acquisition is explicit; SelfTests/Commands/Details/Dashboard and
        # other fixture consumers do not become invented dependencies of this host.
        for hint in ("CraftArmy/SelfTests.lua", "CraftArmy/Commands.lua", "CraftArmy/Details.lua",
                     "CraftArmy/Dashboard.lua", "tests/fixtures/viewport_widgets.lua",
                     "tests/fixtures/viewport_runtime.lua"):
            selected = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertNotIn(owner, {c.get("component") for c in selected["commands"]})

    def test_dashboard_redraw_real_fanout_profiles_and_three_risk_obligations(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        owner = "integration.dashboard_redraw"
        path = "tests/integration/test_dashboard_redraw.lua"
        support = "support.dashboard_redraw"
        fixture = "tests/fixtures/dashboard_redraw.lua"
        self.assertEqual(components[support], {
            "paths": [fixture], "kind": "support",
            "dependencies": ["support.viewport_accounts", "support.viewport_runtime",
                             "support.viewport_widgets", "ca.commands"]})
        self.assertEqual(components[owner], {
            "paths": [path], "kind": "fixture",
            "dependencies": ["validation.host", support, "support.cooking"]})
        self.assertIn("ca.selftests", components["ca.commands"]["dependencies"])
        risks = {"saved_data", "display_ownership", "collection_continuity"}
        for risk in risks:
            self.assertIn(owner, catalog["extended_risks"][risk]["triggers"])
            self.assertIn(owner, catalog["extended_risks"][risk]["suites"])
        for hint in (path, fixture, "tests/dashboard.lua"):
            self.assertNotIn(hint, catalog["retirements"])
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("unit", "integration", "full", "extended"):
            selected = self.runner.plan(root, profile, _system=system)
            hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
            self.assertEqual(owner in hosts, profile != "unit")
            if owner in hosts:
                self.assertEqual(hosts[owner]["layer"], "integration")
                self.assertEqual(hosts[owner]["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
            self.assertEqual(selected["extended_approval"]["required"], profile == "extended")
        extended = {"extended.core_validation", "extended.core_oversized", "extended.startup"}
        for component in (owner, support, "support.viewport_accounts", "support.viewport_runtime",
                          "support.viewport_widgets", "support.cooking", "validation.host", "ca.core",
                          "ca.storage", "ca.data", "ca.knowledge", "ca.collectors", "ca.evidence", "ca.details",
                          "ca.viewmodel", "ca.dashboard", "ca.commands", "ca.selftests"):
            hint, = components[component]["paths"]
            with self.subTest(hint=hint):
                selected = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
                self.assertIn(hint + " -> " + component + " -> dependent:" + owner, hosts[owner]["reasons"])
                self.assertTrue(selected["extended_approval"]["required"])
                for mandatory in extended:
                    self.assertTrue(any("mandatory-extended:" + mandatory in reason
                                        for reason in hosts[mandatory]["reasons"]))
                if hint in (path, fixture):
                    self.assertEqual(set(hosts), extended | {owner} |
                                     ({"integration.dashboard_scroll_queue", "integration.dashboard_native_ui", "integration.dashboard_cleanup"}
                                      if hint == fixture else set()))
                    self.assertEqual({r["id"] for r in selected["required_extended"]}, risks)
        for hint in ("tests/fixtures/core_validation.lua", "tests/integration/test_storage_reentry.lua"):
            selected = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertEqual(selected["execution_status"], "READY")
            self.assertNotIn(owner, {c.get("component") for c in selected["commands"]})

    def test_dashboard_scroll_queue_profiles_isolation_shared_fanout_and_risks(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        owner = "integration.dashboard_scroll_queue"
        path = "tests/integration/test_dashboard_scroll_queue.lua"
        support = "support.dashboard_interaction"
        fixture = "tests/fixtures/dashboard_interaction.lua"
        self.assertEqual(components[support], {
            "paths": [fixture], "kind": "support", "dependencies": ["support.dashboard_redraw"]})
        self.assertEqual(components[owner], {
            "paths": [path], "kind": "fixture",
            "dependencies": ["validation.host", support, "support.cooking"]})
        risks = {"saved_data", "display_ownership", "collection_continuity"}
        for risk in risks:
            self.assertIn(owner, catalog["extended_risks"][risk]["triggers"])
            self.assertIn(owner, catalog["extended_risks"][risk]["suites"])
        for hint in (path, fixture, "tests/dashboard.lua"):
            self.assertNotIn(hint, catalog["retirements"])
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("unit", "integration", "full", "extended"):
            selected = self.runner.plan(root, profile, _system=system)
            self.assertEqual(selected["execution_status"], "READY", selected)
            hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
            self.assertEqual(owner in hosts, profile != "unit")
            if owner in hosts:
                self.assertEqual(hosts[owner]["layer"], "integration")
                self.assertEqual(hosts[owner]["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
            self.assertEqual(selected["extended_approval"]["required"], profile == "extended")
        system.git.assert_not_called()
        extended = {"extended.core_validation", "extended.core_oversized", "extended.startup"}
        for component in (owner, support, "support.dashboard_redraw", "support.viewport_accounts",
                          "support.viewport_runtime", "support.viewport_widgets", "support.cooking",
                          "validation.host", "ca.core", "ca.storage", "ca.data", "ca.knowledge",
                          "ca.collectors", "ca.evidence", "ca.details", "ca.viewmodel",
                          "ca.dashboard", "ca.commands", "ca.selftests"):
            hint, = components[component]["paths"]
            with self.subTest(hint=hint):
                selected = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
                self.assertIn(hint + " -> " + component + " -> dependent:" + owner, hosts[owner]["reasons"])
                self.assertTrue(selected["extended_approval"]["required"])
                for mandatory in extended:
                    self.assertTrue(any("mandatory-extended:" + mandatory in reason
                                        for reason in hosts[mandatory]["reasons"]))
                if hint in (path, fixture, "tests/fixtures/dashboard_redraw.lua"):
                    expected = extended | {owner}
                    if hint != path:
                        expected.add("integration.dashboard_native_ui")
                        expected.add("integration.dashboard_cleanup")
                    if component == "support.dashboard_redraw":
                        expected.add("integration.dashboard_redraw")
                    self.assertEqual(set(hosts), expected)
                    self.assertEqual({r["id"] for r in selected["required_extended"]}, risks)
                    for obligation in selected["required_extended"]:
                        self.assertEqual(obligation["suites"],
                                         catalog["extended_risks"][obligation["id"]]["suites"])
        for hint in ("tests/fixtures/core_validation.lua", "tests/integration/test_storage_reentry.lua",
                     "tests/integration/test_dashboard_redraw.lua"):
            selected = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertEqual(selected["execution_status"], "READY", selected)
            self.assertNotIn(owner, {c.get("component") for c in selected["commands"]})

    def test_dashboard_native_ui_profiles_parse_isolation_fanout_and_risks(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        owner = "integration.dashboard_native_ui"
        path = "tests/integration/test_dashboard_native_ui.lua"
        self.assertEqual(catalog["components"][owner], {
            "paths": [path], "kind": "fixture",
            "dependencies": ["validation.host", "support.dashboard_interaction", "support.cooking"]})
        risks = {"saved_data", "display_ownership", "collection_continuity"}
        for risk in risks:
            self.assertIn(owner, catalog["extended_risks"][risk]["triggers"])
            self.assertIn(owner, catalog["extended_risks"][risk]["suites"])
        self.assertNotIn(path, catalog["retirements"])
        self.assertNotIn("tests/dashboard.lua", catalog["retirements"])
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("unit", "integration", "full", "extended"):
            plan = self.runner.plan(root, profile, _system=system)
            self.assertEqual(plan["execution_status"], "READY", plan)
            hosts = {c.get("component"): c for c in plan["commands"] if c["kind"] == "host"}
            self.assertEqual(owner in hosts, profile != "unit")
            if owner in hosts:
                self.assertEqual(hosts[owner]["layer"], "integration")
                self.assertEqual(hosts[owner]["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
            self.assertEqual(plan["extended_approval"]["required"], profile == "extended")
            if profile == "full":
                parse, = [c for c in plan["commands"] if c["id"] == "parse:" + path]
                self.assertEqual(parse["requested_argv"], ["luac5.1", "-p", path])
        system.git.assert_not_called()
        extended = {"extended.core_validation", "extended.core_oversized", "extended.startup"}
        siblings = {"integration.dashboard_scroll_queue", "integration.dashboard_redraw", "integration.dashboard_cleanup"}
        for component in (owner, "support.dashboard_interaction", "support.dashboard_redraw",
                          "support.viewport_accounts", "support.viewport_runtime", "support.viewport_widgets",
                          "support.cooking", "validation.host", "ca.core", "ca.storage", "ca.data",
                          "ca.knowledge", "ca.collectors", "ca.evidence", "ca.details",
                          "ca.viewmodel", "ca.dashboard", "ca.commands", "ca.selftests"):
            hint, = catalog["components"][component]["paths"]
            with self.subTest(component=component):
                plan = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(plan["execution_status"], "READY", plan)
                hosts = {c.get("component"): c for c in plan["commands"] if c["kind"] == "host"}
                self.assertIn(hint + " -> " + component + " -> dependent:" + owner, hosts[owner]["reasons"])
                self.assertTrue(plan["extended_approval"]["required"])
                for mandatory in extended:
                    self.assertTrue(any("mandatory-extended:" + mandatory in reason
                                        for reason in hosts[mandatory]["reasons"]))
                if component in (owner, "support.dashboard_interaction", "support.dashboard_redraw"):
                    expected = extended | {owner}
                    if component == "support.dashboard_interaction":
                        expected.add("integration.dashboard_scroll_queue")
                        expected.add("integration.dashboard_cleanup")
                    elif component == "support.dashboard_redraw":
                        expected |= siblings
                    self.assertEqual(set(hosts), expected)
                    self.assertEqual({r["id"] for r in plan["required_extended"]}, risks)
                    for obligation in plan["required_extended"]:
                        self.assertEqual(obligation["suites"],
                                         catalog["extended_risks"][obligation["id"]]["suites"])
        for hint in ("tests/fixtures/core_validation.lua", "tests/integration/test_storage_reentry.lua",
                     "tests/integration/test_dashboard_redraw.lua",
                     "tests/integration/test_dashboard_scroll_queue.lua"):
            plan = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertEqual(plan["execution_status"], "READY", plan)
            self.assertNotIn(owner, {c.get("component") for c in plan["commands"]})

    def test_dashboard_cleanup_normal_parse_shared_fanout_risks_and_isolation(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        owner = "integration.dashboard_cleanup"
        path = "tests/integration/test_dashboard_cleanup.lua"
        self.assertEqual(components[owner], {
            "paths": [path], "kind": "fixture",
            "dependencies": ["validation.host", "support.dashboard_interaction", "support.cooking"]})
        risks = {"saved_data", "display_ownership", "collection_continuity"}
        for risk in risks:
            self.assertIn(owner, catalog["extended_risks"][risk]["triggers"])
            self.assertIn(owner, catalog["extended_risks"][risk]["suites"])
        for hint in (path, "tests/fixtures/dashboard_interaction.lua", "tests/dashboard.lua"):
            self.assertNotIn(hint, catalog["retirements"])
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("unit", "integration", "full", "extended"):
            plan = self.runner.plan(root, profile, _system=system)
            self.assertEqual(plan["execution_status"], "READY", plan)
            hosts = {c.get("component"): c for c in plan["commands"] if c["kind"] == "host"}
            self.assertEqual(owner in hosts, profile != "unit")
            if owner in hosts:
                self.assertEqual(hosts[owner]["layer"], "integration")
                self.assertEqual(hosts[owner]["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
            self.assertEqual(plan["extended_approval"]["required"], profile == "extended")
            if profile == "full":
                parse, = [c for c in plan["commands"] if c["id"] == "parse:" + path]
                self.assertEqual(parse["requested_argv"], ["luac5.1", "-p", path])
        system.git.assert_not_called()
        extended = {"extended.core_validation", "extended.core_oversized", "extended.startup"}
        siblings = {"integration.dashboard_scroll_queue", "integration.dashboard_native_ui"}
        for component in (owner, "support.dashboard_interaction", "support.dashboard_redraw",
                          "support.viewport_accounts", "support.viewport_runtime", "support.viewport_widgets",
                          "support.cooking", "validation.host", "ca.core", "ca.storage", "ca.data",
                          "ca.knowledge", "ca.collectors", "ca.evidence", "ca.details",
                          "ca.viewmodel", "ca.dashboard", "ca.commands", "ca.selftests"):
            hint, = components[component]["paths"]
            with self.subTest(component=component):
                plan = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(plan["execution_status"], "READY", plan)
                hosts = {c.get("component"): c for c in plan["commands"] if c["kind"] == "host"}
                self.assertIn(hint + " -> " + component + " -> dependent:" + owner, hosts[owner]["reasons"])
                self.assertTrue(plan["extended_approval"]["required"])
                for mandatory in extended:
                    self.assertTrue(any("mandatory-extended:" + mandatory in reason
                                        for reason in hosts[mandatory]["reasons"]))
                if component in (owner, "support.dashboard_interaction", "support.dashboard_redraw"):
                    expected = extended | {owner}
                    if component != owner:
                        expected |= siblings
                    if component == "support.dashboard_redraw":
                        expected.add("integration.dashboard_redraw")
                    self.assertEqual(set(hosts), expected)
                    self.assertEqual({r["id"] for r in plan["required_extended"]}, risks)
                    for obligation in plan["required_extended"]:
                        self.assertEqual(obligation["suites"],
                                         catalog["extended_risks"][obligation["id"]]["suites"])
        for hint in ("tests/fixtures/core_validation.lua", "tests/integration/test_storage_reentry.lua",
                     "tests/integration/test_dashboard_redraw.lua",
                     "tests/integration/test_dashboard_scroll_queue.lua",
                     "tests/integration/test_dashboard_native_ui.lua"):
            plan = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertEqual(plan["execution_status"], "READY", plan)
            self.assertNotIn(owner, {c.get("component") for c in plan["commands"]})

    def test_storage_reentry_real_fanout_profiles_and_three_risk_obligations(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        owner = "integration.storage_reentry"
        path = "tests/integration/test_storage_reentry.lua"
        self.assertEqual(catalog["components"][owner], {
            "paths": [path], "kind": "fixture",
            "dependencies": ["validation.host", "support.core_validation", "support.cooking",
                             "support.viewport_runtime", "support.viewport_widgets", "ca.commands"]})
        self.assertIn("ca.selftests", catalog["components"]["ca.commands"]["dependencies"])
        self.assertNotIn("ca.selftests", catalog["components"][owner]["dependencies"])
        for risk in ("saved_data", "display_ownership", "collection_continuity"):
            self.assertIn(owner, catalog["extended_risks"][risk]["triggers"])
            self.assertIn(owner, catalog["extended_risks"][risk]["suites"])
        self.assertNotIn(path, catalog["retirements"])
        self.assertNotIn("tests/dashboard.lua", catalog["retirements"])
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("unit", "integration", "full", "extended"):
            selected = self.runner.plan(root, profile, _system=system)
            hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
            self.assertEqual(owner in hosts, profile != "unit")
            if owner in hosts:
                self.assertEqual(hosts[owner]["layer"], "integration")
                self.assertEqual(hosts[owner]["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
            self.assertEqual(selected["extended_approval"]["required"], profile == "extended")
        extended = {"extended.core_validation", "extended.core_oversized", "extended.startup"}
        for hint, component in (
                (path, owner),
                ("tests/fixtures/core_validation.lua", "support.core_validation"),
                ("tests/fixtures/cooking_enchant.lua", "support.cooking"),
                ("tests/fixtures/viewport_runtime.lua", "support.viewport_runtime"),
                ("tests/fixtures/viewport_widgets.lua", "support.viewport_widgets"),
                ("CraftArmy/Commands.lua", "ca.commands"), ("CraftArmy/SelfTests.lua", "ca.selftests"),
                ("CraftArmy/Storage.lua", "ca.storage"), ("CraftArmy/Dashboard.lua", "ca.dashboard")):
            with self.subTest(hint=hint):
                selected = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
                self.assertIn(hint + " -> " + component + " -> dependent:" + owner, hosts[owner]["reasons"])
                self.assertTrue(selected["extended_approval"]["required"])
                for mandatory in extended:
                    self.assertTrue(any("mandatory-extended:" + mandatory in reason
                                        for reason in hosts[mandatory]["reasons"]))
                if hint == path:
                    self.assertEqual(set(hosts), extended | {owner})
                    self.assertEqual({r["id"] for r in selected["required_extended"]},
                                     {"saved_data", "display_ownership", "collection_continuity"})
        for hint in ("tests/fixtures/viewport_accounts.lua", "tests/integration/test_storage_migration.lua"):
            selected = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertNotIn(owner, {c.get("component") for c in selected["commands"]})

    def test_native_repair_composition_normal_profiles_and_real_affected_fanout(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        owners = {"integration.native_" + suffix for suffix in ("publication", "repair", "input")}
        self.assertEqual(components["support.viewport_repair"], {
            "paths": ["tests/fixtures/viewport_repair.lua"], "kind": "support",
            "dependencies": ["support.viewport_runtime", "support.viewport_scroll", "support.viewport_native",
                             "support.viewport_widgets", "support.viewport_surface"]})
        risk = catalog["extended_risks"]["display_ownership"]
        self.assertTrue(owners <= set(risk["triggers"]))
        self.assertTrue(owners <= set(risk["suites"]))
        for owner in owners:
            self.assertEqual(components[owner], {
                "paths": ["tests/integration/test_" + owner.split(".")[1] + ".lua"],
                "dependencies": ["validation.host", "support.viewport_repair", "support.core_validation", "support.cooking"],
                "kind": "fixture"})
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("unit", "integration", "full", "extended"):
            selected = self.runner.plan(root, profile, _system=system)
            hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
            self.assertEqual(owners & hosts.keys(), set() if profile == "unit" else owners)
            self.assertEqual(selected["extended_approval"]["required"], profile == "extended")
            for owner in owners & hosts.keys():
                self.assertEqual(hosts[owner]["layer"], "integration")
                self.assertEqual(hosts[owner]["requested_argv"],
                                 ["lua5.1", "tests/run_profile.lua", components[owner]["paths"][0]])
        hints = [(components[o]["paths"][0], {o}, {"extended.startup"}) for o in sorted(owners)]
        hints += [("tests/fixtures/viewport_repair.lua", owners, {"extended.startup"})]
        for support in ("viewport_runtime", "viewport_scroll", "viewport_native", "viewport_widgets", "viewport_surface"):
            mandatory = {"extended.startup"}
            if support in ("viewport_runtime", "viewport_widgets"):
                mandatory |= {"extended.core_validation", "extended.core_oversized"}
            hints.append(("tests/fixtures/" + support + ".lua", owners, mandatory))
        for hint, expected, mandatory in hints:
            with self.subTest(hint=hint):
                selected = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
                self.assertEqual(owners & hosts.keys(), expected)
                self.assertTrue(selected["extended_approval"]["required"])
                for extended in mandatory:
                    self.assertTrue(any("mandatory-extended:" + extended in r for r in hosts[extended]["reasons"]))
                if hint == "tests/fixtures/viewport_repair.lua" or hint.startswith("tests/integration/test_native_"):
                    self.assertEqual(set(hosts), expected | {"extended.startup"} |
                                     ({"integration.native_tool_letters", "integration.native_movement",
                                       "integration.native_scheduling", "integration.native_qualification",
                                       "integration.native_surfaces", "integration.native_lifecycle",
                                       "integration.native_containment", "integration.native_collection"}
                                      if hint == "tests/fixtures/viewport_repair.lua" else set()))
        for hint in ("CraftArmy/SelfTests.lua", "CraftArmy/Commands.lua"):
            selected = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertFalse(owners & {c.get("component") for c in selected["commands"]})
        for hint in ("CraftArmy/Dashboard.lua", "CraftArmy/Storage.lua", "tests/fixtures/viewport_accounts.lua"):
            selected = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertTrue(owners <= {c.get("component") for c in selected["commands"]})
        self.assertIn("tests/native_viewport.lua", catalog["retirements"])
        self.assertNotIn("tests/dashboard.lua", catalog["retirements"])

    def test_n07_tool_letters_registration_normal_selection_and_risk_fanout(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        owner = "integration.native_tool_letters"
        path = "tests/integration/test_native_tool_letters.lua"
        self.assertEqual(catalog["components"][owner], {
            "paths": [path], "dependencies": ["validation.host", "support.viewport_repair", "support.viewport_surface", "support.cooking"],
            "kind": "fixture"})
        for side in ("triggers", "suites"):
            self.assertIn(owner, catalog["extended_risks"]["display_ownership"][side])
            for risk in ("saved_data", "collection_continuity", "profession_evidence"):
                self.assertNotIn(owner, catalog["extended_risks"][risk][side])
        self.assertIn("tests/native_viewport.lua", catalog["retirements"])
        self.assertNotIn("fixture.native", catalog["components"])
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("full", "integration", "unit"):
            selected = self.runner.plan(root, profile, _system=system)
            self.assertEqual(selected["execution_status"], "READY", selected)
            hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
            self.assertEqual(owner in hosts, profile != "unit")
            if owner in hosts:
                self.assertEqual(hosts[owner]["layer"], "integration")
                self.assertEqual(hosts[owner]["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
            self.assertFalse(selected["extended_approval"]["required"])
        for hint, component in (
                (path, owner), ("tests/fixtures/viewport_repair.lua", "support.viewport_repair"),
                ("tests/fixtures/cooking_enchant.lua", "support.cooking"),
                *[("tests/fixtures/" + name + ".lua", "support." + name) for name in (
                    "viewport_runtime", "viewport_scroll", "viewport_native", "viewport_widgets", "viewport_surface")],
                ("CraftArmy/Dashboard.lua", "ca.dashboard"), ("CraftArmy/Storage.lua", "ca.storage")):
            with self.subTest(hint=hint):
                selected = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
                self.assertIn(hint + " -> " + component + " -> dependent:" + owner, hosts[owner]["reasons"])
                self.assertTrue(selected["extended_approval"]["required"])
                self.assertTrue(any("mandatory-extended:extended.startup" in reason
                                    for reason in hosts["extended.startup"]["reasons"]))
                if hint == path:
                    self.assertEqual(set(hosts), {owner, "extended.startup"})
                    self.assertEqual({risk["id"] for risk in selected["required_extended"]}, {"display_ownership"})
                if hint == "tests/fixtures/viewport_repair.lua":
                    self.assertEqual(set(hosts), {owner, "integration.native_publication",
                                                 "integration.native_repair", "integration.native_input",
                                                 "integration.native_movement", "integration.native_scheduling",
                                                 "integration.native_qualification", "integration.native_surfaces",
                                                 "integration.native_lifecycle", "integration.native_containment",
                                                 "integration.native_collection",
                                                 "extended.startup"})
                if hint in ("tests/fixtures/cooking_enchant.lua", "tests/fixtures/viewport_runtime.lua",
                            "tests/fixtures/viewport_widgets.lua", "CraftArmy/Storage.lua", "CraftArmy/Dashboard.lua"):
                    for mandatory in ("extended.core_validation", "extended.core_oversized"):
                        self.assertTrue(any("mandatory-extended:" + mandatory in reason
                                            for reason in hosts[mandatory]["reasons"]))
        for hint in ("CraftArmy/SelfTests.lua", "CraftArmy/Commands.lua",
                     "tests/integration/test_native_input.lua"):
            selected = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertNotIn(owner, {c.get("component") for c in selected["commands"]})

    def test_n07_missing_mapped_host_blocks_full_and_affected_planning(self):
        root = SCRIPT.parent.parent
        path = "tests/integration/test_native_tool_letters.lua"
        system = mock.Mock(); system.git.return_value = b""
        names = [name for name in self.runner.inventory(root) if name != path]
        for profile in ("full", "affected"):
            selected = self.runner.plan(root, profile, [path], _system=system, _names=names)
            self.assertEqual(selected["execution_status"], "BLOCKED")
            self.assertEqual(selected["commands"], [])
            self.assertEqual(selected["reasons"], ["missing mapped input: " + path])

    def test_native_remaining_batch_exact_imports_profiles_fanout_and_mapped_risks(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        common = ["validation.host", "support.native_observer", "support.viewport_repair"]
        imports = {
            "movement": common + ["support.viewport_runtime", "support.viewport_scroll",
                                   "support.viewport_widgets", "support.core_validation"],
            "scheduling": common + ["support.core_validation", "support.viewport_runtime"],
            "qualification": common + ["support.viewport_surface", "support.core_validation"],
            "surfaces": common + ["support.core_validation", "support.viewport_surface"],
            "lifecycle": common,
            "containment": common,
            "collection": ["validation.host", "support.native_observer", "support.collection_continuity",
                           "support.viewport_widgets", "support.viewport_repair",
                           "support.viewport_surface", "support.core_validation"],
        }
        owners = {"integration.native_" + suffix for suffix in imports}
        self.assertEqual(catalog["components"]["support.native_observer"], {
            "paths": ["tests/fixtures/native_observer.lua"], "dependencies": [], "kind": "support"})
        for suffix, dependencies in imports.items():
            owner = "integration.native_" + suffix
            self.assertEqual(catalog["components"][owner], {
                "paths": ["tests/integration/test_native_" + suffix + ".lua"],
                "dependencies": dependencies, "kind": "fixture"})
            for side in ("triggers", "suites"):
                self.assertIn(owner, catalog["extended_risks"]["display_ownership"][side])
                self.assertEqual(owner in catalog["extended_risks"]["collection_continuity"][side],
                                 suffix == "collection")
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("unit", "full", "integration", "extended"):
            selected = self.runner.plan(root, profile, _system=system)
            self.assertEqual(selected["execution_status"], "READY", selected)
            hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
            self.assertEqual(owners & hosts.keys(), set() if profile == "unit" else owners)
            self.assertEqual(selected["extended_approval"]["required"], profile == "extended")
            for owner in owners & hosts.keys():
                self.assertEqual(hosts[owner]["layer"], "integration")
                self.assertEqual(hosts[owner]["requested_argv"],
                                 ["lua5.1", "tests/run_profile.lua", catalog["components"][owner]["paths"][0]])
        for owner in sorted(owners):
            path = catalog["components"][owner]["paths"][0]
            selected = self.runner.plan(root, "affected", [path], _system=system)
            hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
            self.assertEqual(set(hosts), {owner, "extended.startup"})
            risks = {"display_ownership"} | ({"collection_continuity"} if owner.endswith(".native_collection") else set())
            self.assertEqual({r["id"] for r in selected["required_extended"]}, risks)
            self.assertTrue(selected["extended_approval"]["required"])
            self.assertTrue(any("mandatory-extended:extended.startup" in r for r in hosts["extended.startup"]["reasons"]))
        for hint, component, expected in (
                ("tests/fixtures/native_observer.lua", "support.native_observer", owners),
                ("tests/fixtures/viewport_repair.lua", "support.viewport_repair", owners),
                ("tests/fixtures/viewport_runtime.lua", "support.viewport_runtime", owners),
                ("tests/fixtures/viewport_scroll.lua", "support.viewport_scroll", owners),
                ("tests/fixtures/viewport_native.lua", "support.viewport_native", owners),
                ("tests/fixtures/viewport_widgets.lua", "support.viewport_widgets", owners),
                ("tests/fixtures/viewport_surface.lua", "support.viewport_surface", owners),
                ("tests/fixtures/viewport_accounts.lua", "support.viewport_accounts", owners),
                ("tests/fixtures/collection_continuity.lua", "support.collection_continuity", {"integration.native_collection"}),
                ("CraftArmy/Commands.lua", "ca.commands", {"integration.native_collection"}),
                ("CraftArmy/Dashboard.lua", "ca.dashboard", owners),
                ("CraftArmy/Storage.lua", "ca.storage", owners),
                ("CraftArmy/ViewModel.lua", "ca.viewmodel", owners)):
            with self.subTest(hint=hint):
                selected = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
                self.assertEqual(owners & hosts.keys(), expected)
                for owner in expected:
                    self.assertIn(hint + " -> " + component + " -> dependent:" + owner, hosts[owner]["reasons"])
                self.assertTrue(selected["extended_approval"]["required"])
                self.assertIn("extended.startup", hosts)
                if hint == "tests/fixtures/native_observer.lua":
                    self.assertEqual(set(hosts), owners | {"extended.startup"})
                    self.assertEqual({r["id"] for r in selected["required_extended"]},
                                     {"display_ownership", "collection_continuity"})
                if hint in ("tests/fixtures/viewport_runtime.lua", "tests/fixtures/viewport_widgets.lua",
                            "CraftArmy/Commands.lua", "CraftArmy/Dashboard.lua", "CraftArmy/Storage.lua"):
                    for mandatory in ("extended.core_validation", "extended.core_oversized", "extended.startup"):
                        self.assertTrue(any("mandatory-extended:" + mandatory in reason
                                            for reason in hosts[mandatory]["reasons"]))
        selected = self.runner.plan(root, "affected", ["CraftArmy/SelfTests.lua"], _system=system)
        self.assertEqual(owners & {c.get("component") for c in selected["commands"]}, {"integration.native_collection"})
        self.assertIn("tests/native_viewport.lua", catalog["retirements"])
        self.assertNotIn("fixture.native", catalog["components"])

    def test_each_remaining_native_host_missing_discovery_blocks_normal_and_affected(self):
        root = SCRIPT.parent.parent
        system = mock.Mock(); system.git.return_value = b""
        names = self.runner.inventory(root)
        for suffix in ("movement", "scheduling", "qualification", "surfaces", "lifecycle", "containment", "collection"):
            path = "tests/integration/test_native_" + suffix + ".lua"
            with self.subTest(path=path):
                for profile in ("full", "affected"):
                    selected = self.runner.plan(root, profile, [path], _system=system,
                                                _names=[name for name in names if name != path])
                    self.assertEqual(selected["execution_status"], "BLOCKED")
                    self.assertEqual(selected["commands"], [])
                    self.assertEqual(selected["reasons"], ["missing mapped input: " + path])

    def test_native_owner_retired_hint_and_deletion_union_select_all_eleven(self):
        root = SCRIPT.parent.parent
        retired = "tests/native_viewport.lua"
        evidence = "docs/references/test-categorisation.md#native-viewport-owner-retirement"
        catalog = self.runner.load_catalog(root)
        rule = {"replacements": NATIVE_REPLACEMENTS, "evidence": evidence}
        self.assertEqual(catalog["retirements"][retired], rule)
        self.assertFalse((root / retired).exists())
        self.assertNotIn("fixture.native", catalog["components"])
        for component in catalog["components"].values():
            self.assertNotIn(retired, component["paths"])
            self.assertNotIn("fixture.native", component["dependencies"])
        for risk in catalog["extended_risks"].values():
            self.assertNotIn("fixture.native", risk["triggers"])
            self.assertNotIn("fixture.native", risk["suites"])
        changed = (retired + "\0").encode()
        original = self.runner.input_stream
        def safe(path):
            self.assertNotEqual(path.relative_to(root).as_posix(), retired, "never open retired native source")
            return original(path)
        with mock.patch.object(self.runner, "input_stream", side_effect=safe):
            for inventory, hints in (((b"", b"", b""), [retired]),
                                     ((changed, b"", b""), []), ((b"", changed, b""), []),
                                     ((changed, changed, b""), [retired, retired])):
                with self.subTest(inventory=inventory):
                    system = mock.Mock(); system.git.side_effect = inventory
                    selected = self.runner.plan(root, "affected", hints, _system=system)
                    self.assertEqual(selected["execution_status"], "READY", selected)
                    self.assertEqual(selected["changes"], [retired])
                    self.assertIn({"path": retired, **rule}, selected["retirements"])
                    hosts = {c["component"]: c for c in selected["commands"] if c["kind"] == "host"}
                    self.assertEqual(set(hosts), set(NATIVE_REPLACEMENTS) | {"extended.startup"})
                    self.assertFalse(any(c["kind"] == "legacy_integration" for c in selected["commands"]))
                    for owner in NATIVE_REPLACEMENTS:
                        path = catalog["components"][owner]["paths"][0]
                        self.assertEqual(hosts[owner]["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
                        self.assertEqual(hosts[owner]["layer"], "integration")
                        self.assertTrue(any(retired + " -> retirement:" + evidence in reason
                                            and "dependent:" + owner in reason for reason in hosts[owner]["reasons"]))
                    self.assertEqual({r["id"] for r in selected["required_extended"]},
                                     {"display_ownership", "collection_continuity"})
                    self.assertTrue(selected["extended_approval"]["required"])
                    for risk in selected["required_extended"]:
                        self.assertEqual(risk["extended_only_suites"], ["extended.startup"])
                        self.assertTrue(any("mandatory-extended:extended.startup" in reason and risk["id"] in reason
                                            for reason in hosts["extended.startup"]["reasons"]))
                    self.assertNotIn(retired, selected["lua_paths"])
                    self.assertFalse(any(c["path"] == retired for c in selected["commands"]))
            system = mock.Mock(); system.git.return_value = b""
            for profile in ("full", "integration", "unit"):
                selected = self.runner.plan(root, profile, [retired], _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                hosts = {c.get("component") for c in selected["commands"] if c["kind"] == "host"}
                self.assertEqual(hosts & set(NATIVE_REPLACEMENTS),
                                 set() if profile == "unit" else set(NATIVE_REPLACEMENTS))
                self.assertFalse(selected["extended_approval"]["required"])
                self.assertFalse(any(c.get("layer") == "extended" or c["path"] == retired for c in selected["commands"]))
            system.git.assert_not_called()

    def test_native_retirement_each_missing_replacement_or_empty_mapping_blocks(self):
        root = SCRIPT.parent.parent
        retired = "tests/native_viewport.lua"
        catalog = self.runner.load_catalog(root)
        names = self.runner.inventory(root)
        system = mock.Mock(); system.git.return_value = b""
        for owner in NATIVE_REPLACEMENTS:
            missing = catalog["components"][owner]["paths"][0]
            with self.subTest(owner=owner):
                for profile in ("full", "affected"):
                    selected = self.runner.plan(root, profile, [retired], _system=system,
                                                _names=[name for name in names if name != missing])
                    self.assertEqual(selected["execution_status"], "BLOCKED")
                    self.assertEqual(selected["commands"], [])
                    self.assertEqual(selected["reasons"], ["missing mapped input: " + missing])
        catalog["retirements"][retired]["replacements"] = []
        selected = self.runner.plan(root, "affected", [retired], _system=system, _catalog=catalog)
        self.assertEqual(selected["execution_status"], "BLOCKED")
        self.assertEqual(selected["commands"], [])
        self.assertIn("invalid retirement replacements", selected["reasons"][0])

    def test_storage_ownership_normal_selection_and_saved_data_obligations(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        owner = "integration.storage_ownership"
        path = "tests/integration/test_storage_ownership.lua"
        self.assertEqual(catalog["components"][owner], {
            "paths": [path],
            "dependencies": ["validation.host", "support.core_validation", "support.cooking"],
            "kind": "fixture"})
        risk = catalog["extended_risks"]["saved_data"]
        self.assertIn(owner, risk["triggers"])
        self.assertIn(owner, risk["suites"])
        self.assertNotIn(path, catalog["retirements"])
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("full", "integration", "unit"):
            with self.subTest(profile=profile):
                selected = self.runner.plan(root, profile, _system=system)
                hosts = {c["component"]: c for c in selected["commands"] if c["kind"] == "host"}
                self.assertEqual(owner in hosts, profile != "unit")
                if owner in hosts:
                    self.assertEqual(hosts[owner]["layer"], "integration")
                    self.assertEqual(hosts[owner]["requested_argv"],
                                     ["lua5.1", "tests/run_profile.lua", path])
                self.assertFalse(selected["extended_approval"]["required"])
        for hint, component in (("CraftArmy/Core.lua", "ca.core"),
                                 ("CraftArmy/Storage.lua", "ca.storage")):
            with self.subTest(hint=hint):
                selected = self.runner.plan(root, "affected", [hint], _system=system)
                command = next(c for c in selected["commands"] if c.get("component") == owner)
                self.assertIn(hint + " -> " + component + " -> dependent:" + owner,
                              command["reasons"])
        selected = self.runner.plan(root, "affected", [path], _system=system)
        self.assertEqual(selected["changes"], [path])
        self.assertEqual(selected["execution_status"], "READY", selected)
        self.assertTrue(selected["extended_approval"]["required"])
        saved = next(r for r in selected["required_extended"] if r["id"] == "saved_data")
        self.assertEqual(saved["suites"], risk["suites"])
        commands = {c.get("component"): c for c in selected["commands"]}
        self.assertIn(owner, commands)
        for extended in ("extended.core_validation", "extended.core_oversized"):
            self.assertTrue(any("mandatory-extended:" + extended in reason
                                for reason in commands[extended]["reasons"]))
        # A test-file change is not a fictitious source/SelfTests/Details dependency.
        for hint in ("CraftArmy/SelfTests.lua", "CraftArmy/Details.lua"):
            selected = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertNotIn(owner, {c.get("component") for c in selected["commands"]})

    def test_oversized_replacements_keep_original_and_saved_data_gate(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        self.assertNotIn("tests/dashboard.lua", catalog["retirements"])
        self.assertTrue((root / "tests/dashboard.lua").is_file())
        self.assertEqual(components["support.core_oversized"], {
            "paths": ["tests/fixtures/core_oversized.lua"],
            "dependencies": ["support.core_validation"], "kind": "support"})
        owners = {layer + ".core_oversized" for layer in ("unit", "integration", "extended")}
        for owner in owners:
            layer = owner.split(".")[0]
            self.assertEqual(components[owner], {
                "paths": ["tests/" + layer + "/test_core_oversized.lua"],
                "dependencies": ["validation.host", "support.core_oversized"], "kind": "fixture"})
        risk = catalog["extended_risks"]["saved_data"]
        self.assertTrue(owners <= set(risk["suites"]))
        self.assertTrue(owners | {"support.core_oversized", "fixture.dashboard"} <= set(risk["triggers"]))
        system = mock.Mock(); system.git.return_value = b""
        extended_owner = {"extended.core_oversized"}
        rows = (
            ("tests/fixtures/core_oversized.lua", owners),
            ("tests/fixtures/core_validation.lua", owners),
            ("CraftArmy/Core.lua", owners),
            ("CraftArmy/Storage.lua", owners),
            ("tests/unit/test_core_oversized.lua", {"unit.core_oversized"} | extended_owner),
            ("tests/integration/test_core_oversized.lua", {"integration.core_oversized"} | extended_owner),
            ("tests/extended/test_core_oversized.lua", extended_owner),
            ("tests/dashboard.lua", extended_owner),
        )
        for hint, expected in rows:
            with self.subTest(hint=hint):
                selected = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                hosts = {c.get("component"): c for c in selected["commands"] if c["kind"] == "host"}
                self.assertEqual(owners & hosts.keys(), expected)
                self.assertIn("saved_data", {r["id"] for r in selected["required_extended"]})
                if hint == "tests/dashboard.lua":
                    dashboard = [c for c in selected["commands"] if c.get("component") == "fixture.dashboard"]
                    self.assertEqual([c["requested_argv"] for c in dashboard],
                                     [["lua5.1", "tests/dashboard.lua"]])
                self.assertTrue(selected["extended_approval"]["required"])
                self.assertTrue(any("mandatory-extended:extended.core_oversized" in r
                                    for r in hosts["extended.core_oversized"]["reasons"]))
        for profile in ("unit", "integration", "full"):
            selected = self.runner.plan(root, profile, _system=system)
            self.assertEqual(selected["execution_status"], "READY", selected)
            selected_owners = {c.get("component") for c in selected["commands"] if c["kind"] == "host"}
            self.assertEqual(owners & selected_owners,
                             {"unit.core_oversized", "integration.core_oversized"} if profile == "full"
                             else {profile + ".core_oversized"})
            self.assertFalse(selected["extended_approval"]["required"])
            self.assertFalse(any(c.get("component") == "extended.core_oversized"
                                 for c in selected["commands"] if c["kind"] == "host"))
            if profile == "full":
                self.assertIn("parse:tests/extended/test_core_oversized.lua",
                              [c["id"] for c in selected["commands"]])
        selected = self.runner.plan(root, "extended", _system=system)
        self.assertEqual(selected["execution_status"], "READY", selected)
        self.assertEqual(owners & {c.get("component") for c in selected["commands"] if c["kind"] == "host"},
                         owners)
        self.assertTrue(selected["extended_approval"]["required"])

    def test_startup_extended_actual_repository_hints_select_mandatory_rich_workload(self):
        root = SCRIPT.parent.parent
        system = mock.Mock(); system.git.return_value = b""
        for hint in ("tests/fixtures/startup_dashboard.lua", "CraftArmy/Dashboard.lua",
                     "CraftArmy/Collectors.lua", "tests/extended/test_startup_recovery.lua"):
            with self.subTest(hint=hint):
                selected = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                hosts = [c for c in selected["commands"] if c.get("component") == "extended.startup"]
                self.assertEqual(len(hosts), 1)
                entry = hosts[0]
                self.assertEqual((entry["id"], entry["layer"], entry["requested_argv"]), (
                    "host:tests/extended/test_startup_recovery.lua", "extended",
                    ["lua5.1", "tests/run_profile.lua", "tests/extended/test_startup_recovery.lua"]))
                self.assertTrue(any(hint + " -> " in reason and "dependent:extended.startup" in reason
                                    for reason in entry["reasons"]))
                self.assertTrue(any("mandatory-extended:extended.startup" in reason for reason in entry["reasons"]))
                self.assertTrue(selected["extended_approval"]["required"])

    def test_startup_extended_actual_profiles_keep_normal_execution_separate_from_static_parse(self):
        root = SCRIPT.parent.parent
        path = "tests/extended/test_startup_recovery.lua"
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("full", "integration", "unit", "extended"):
            selected = self.runner.plan(root, profile, _system=system)
            hosts = [c for c in selected["commands"] if c["kind"] == "host" and c["path"] == path]
            self.assertEqual(len(hosts), 1 if profile == "extended" else 0)
            self.assertIn(path, selected["lua_paths"])
            self.assertEqual(selected["extended_approval"]["required"], profile == "extended")
            if profile == "full":
                self.assertIn("parse:" + path, [c["id"] for c in selected["commands"]])
                self.assertTrue({"luacheck", "stylua"} <= {c["id"] for c in selected["commands"]})
                legacy = {c["path"] for c in selected["commands"] if c["kind"] == "legacy_integration"}
                self.assertEqual(len(legacy), 13)
                self.assertNotIn("tests/startup_recovery.lua", legacy)
        system.git.assert_not_called()

    def test_shared_widgets_direct_consumers_and_remaining_helper_edges(self):
        root = SCRIPT.parent.parent
        components = self.runner.load_catalog(root)["components"]
        consumers = {"fixture.refresh", "fixture.collection", "fixture.fontstring",
                     "fixture.diff", "fixture.transactions", "fixture.cache"}
        for owner in consumers:
            self.assertIn("support.viewport_widgets", components[owner]["dependencies"], owner)
        self.assertEqual(components["fixture.collection"]["dependencies"],
                         ["support.collection_continuity", "support.viewport_widgets"])
        system = mock.Mock(); system.git.return_value = b""

        def selected(path):
            plan = self.runner.plan(root, "affected", [path], _system=system)
            self.assertEqual(plan["execution_status"], "READY", plan)
            return plan, {c.get("component") for c in plan["commands"]
                          if c["kind"] in ("host", "legacy_integration")}

        plan, owners = selected("tests/fixtures/viewport_widgets.lua")
        self.assertEqual(owners, consumers | {"integration.ready_scrolling", "integration.viewport_runtime",
                                               "integration.embedded_native_seed",
                                               "integration.knowledge_lifecycle", "integration.knowledge_storage",
                                               "integration.legacy_scroll_budgets", "integration.legacy_scroll_surfaces",
                                               "integration.legacy_scroll_admission",
                                                   "integration.legacy_scroll_ownership", "integration.scroll_budgets", "integration.scroll_surfaces", "integration.scroll_revocation", "integration.scroll_ownership", "integration.scroll_handoff",
                                              "fixture.setter", "integration.viewport_fixtures",
                                              "fixture.expansion", "fixture.completion", "fixture.gathering",
                                              "integration.storage_batch", "integration.storage_reentry",
                                               "integration.dashboard_redraw", "integration.dashboard_scroll_queue", "integration.dashboard_native_ui",
                                               "integration.dashboard_cleanup",
                                               "integration.native_input", "integration.native_publication", "integration.native_repair", "integration.native_tool_letters", "extended.core_validation",
                                               "integration.native_movement", "integration.native_scheduling",
                                               "integration.native_qualification", "integration.native_surfaces",
                                               "integration.native_lifecycle", "integration.native_containment", "integration.native_collection",
                                              "extended.core_oversized", "extended.startup"})
        self.assertTrue(plan["extended_approval"]["required"])
        for path, expected in (
                ("tests/refresh_continuity.lua", {"fixture.refresh"}),
                ("tests/collection_continuity.lua", {"fixture.collection"})):
            with self.subTest(path=path):
                plan, owners = selected(path)
                self.assertEqual(owners, expected)
                self.assertFalse(plan["extended_approval"]["required"])
        for path in ("CraftArmy/Dashboard.lua", "CraftArmy/Collectors.lua", "CraftArmy/Commands.lua"):
            plan, owners = selected(path)
            self.assertTrue({"extended.startup", "extended.core_validation",
                             "extended.core_oversized"} <= owners)
            self.assertTrue(plan["extended_approval"]["required"])
        system.git.reset_mock()
        full = self.runner.plan(root, "full", _system=system)
        self.assertEqual(full["execution_status"], "READY")
        self.assertTrue(consumers <= {c.get("component") for c in full["commands"]})
        self.assertFalse(any(c.get("layer") == "extended" for c in full["commands"]))
        self.assertFalse(full["extended_approval"]["required"])
        system.git.assert_not_called()

    def test_viewport_runtime_supports_detach_owners_and_keep_real_risk_edges(self):
        root = SCRIPT.parent.parent
        components = self.runner.load_catalog(root)["components"]
        runtime = {"fixture.refresh", "fixture.fontstring", "fixture.diff",
                   "fixture.transactions", "fixture.cache", "integration.viewport_runtime",
                   "fixture.expansion", "fixture.completion", "fixture.gathering", "fixture.collection", "integration.scroll_handoff"}
        scroll = {"fixture.diff", "fixture.transactions",
                  "fixture.cache", "integration.viewport_runtime"}
        native = {"fixture.transactions", "fixture.cache", "integration.viewport_runtime"}
        production = {"ca.core", "ca.storage", "ca.data", "ca.knowledge", "ca.collectors",
                      "ca.evidence", "ca.details", "ca.viewmodel", "ca.dashboard"}
        self.assertEqual(set(components["support.viewport_runtime"]["dependencies"]),
                         production | {"support.viewport_widgets"})
        self.assertEqual(components["support.viewport_scroll"]["dependencies"],
                         ["support.viewport_runtime", "support.viewport_accounts"])
        self.assertEqual(set(components["support.viewport_native"]["dependencies"]),
                         production | {"support.viewport_runtime", "support.viewport_widgets", "support.viewport_surface"})
        for support, expected in (("viewport_runtime", runtime), ("viewport_scroll", scroll),
                                  ("viewport_native", native)):
            self.assertEqual(components["support." + support]["paths"], ["tests/fixtures/" + support + ".lua"])
            self.assertEqual(components["support." + support]["kind"], "support")
            direct = expected - {"integration.viewport_runtime", "fixture.collection"}
            for owner in direct:
                self.assertIn("support." + support, components[owner]["dependencies"])
        system = mock.Mock(); system.git.return_value = b""
        for support, expected in (("viewport_runtime", runtime), ("viewport_scroll", scroll),
                                  ("viewport_native", native)):
            selected = self.runner.plan(root, "affected", ["tests/fixtures/" + support + ".lua"], _system=system)
            self.assertEqual(selected["execution_status"], "READY")
            if support == "viewport_runtime":
                expected = expected | {"integration.storage_batch", "integration.storage_reentry", "extended.core_validation",
                                         "integration.embedded_native_seed",
                                         "integration.knowledge_lifecycle", "integration.knowledge_storage",
                                        "integration.legacy_scroll_budgets", "integration.legacy_scroll_surfaces",
                                        "integration.legacy_scroll_admission",
                                        "integration.legacy_scroll_ownership",
                                        "integration.dashboard_redraw", "integration.dashboard_scroll_queue", "integration.dashboard_native_ui",
                                        "integration.dashboard_cleanup",
                                       "extended.core_oversized", "extended.startup"}
            expected = expected | {"integration.native_input", "integration.native_publication",
                                   "integration.native_repair", "integration.native_tool_letters", "extended.startup"}
            expected |= {"integration.native_movement", "integration.native_scheduling",
                         "integration.native_qualification", "integration.native_surfaces",
                         "integration.native_lifecycle", "integration.native_containment", "integration.native_collection"}
            if support in ("viewport_runtime", "viewport_scroll"):
                expected = expected | {"integration.scroll_budgets", "integration.scroll_surfaces", "integration.scroll_revocation", "integration.scroll_ownership"}
            self.assertEqual({c.get("component") for c in selected["commands"]
                              if c["kind"] in ("host", "legacy_integration")}, expected)
            self.assertTrue(selected["extended_approval"]["required"])
        for owner, path in (("fixture.refresh", "refresh_continuity"),
                             ("fixture.diff", "render_diff"),
                            ("fixture.transactions", "render_transactions"), ("fixture.cache", "display_cache"),
                            ("fixture.fontstring", "fontstring_continuity")):
            with self.subTest(owner=owner):
                selected = self.runner.plan(root, "affected", ["tests/" + path + ".lua"], _system=system)
                self.assertEqual(selected["execution_status"], "READY")
                self.assertEqual({c.get("component") for c in selected["commands"]
                                  if c["kind"] in ("host", "legacy_integration")}, {owner})
                self.assertFalse({"fixture.refresh", "fixture.scroll", "fixture.native"}
                                 & set(components[owner]["dependencies"]))
                if owner != "fixture.refresh":
                    self.assertIn("support.collection_continuity", components[owner]["dependencies"])
        self.assertIn("support.display_counts", components["fixture.cache"]["dependencies"])
        self.assertEqual(components["fixture.setter"]["dependencies"], ["support.legacy_viewport"])
        for hint in ("CraftArmy/Dashboard.lua", "CraftArmy/SelfTests.lua"):
            selected = self.runner.plan(root, "affected", [hint], _system=system)
            owners = {c.get("component") for c in selected["commands"]}
            if hint == "CraftArmy/Dashboard.lua":
                self.assertTrue(runtime <= owners)
            else:
                self.assertTrue((runtime - {"fixture.refresh", "fixture.completion", "fixture.gathering"}) <= owners)
                self.assertFalse({"fixture.refresh", "fixture.completion", "fixture.gathering"} & owners)
            self.assertTrue({"extended.startup", "extended.core_validation", "extended.core_oversized"} <= owners)
            self.assertTrue(selected["extended_approval"]["required"])
        system.git.reset_mock()
        full = self.runner.plan(root, "full", _system=system)
        self.assertEqual(full["execution_status"], "READY")
        self.assertFalse(full["extended_approval"]["required"])
        self.assertFalse(any(c.get("layer") == "extended" for c in full["commands"]))
        self.assertIn(["lua5.1", "tests/run_profile.lua", "tests/integration/test_viewport_runtime.lua"],
                      [c["requested_argv"] for c in full["commands"]])
        system.git.assert_not_called()

    def test_s01_scroll_budgets_actual_composition_normal_discovery_and_risk_selection(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        owner = "integration.scroll_budgets"
        path = "tests/integration/test_scroll_budgets.lua"
        support = "support.scroll_performance"
        self.assertEqual(components[owner], {
            "paths": [path], "dependencies": ["validation.host", support], "kind": "fixture"})
        self.assertEqual(components[support], {
            "paths": ["tests/fixtures/scroll_performance.lua"], "kind": "support",
            "dependencies": ["support.viewport_runtime", "support.viewport_scroll", "support.viewport_widgets"]})
        # All four implemented scroll slices directly compose the common support.
        self.assertEqual({key for key, value in components.items() if support in value["dependencies"]},
                          {owner, "integration.scroll_surfaces", "integration.scroll_revocation", "integration.scroll_ownership"})
        for side in ("triggers", "suites"):
            self.assertIn(owner, catalog["extended_risks"]["display_ownership"][side])
            self.assertNotIn(owner, catalog["extended_risks"]["saved_data"][side])
            self.assertNotIn(owner, catalog["extended_risks"]["collection_continuity"][side])
        system = mock.Mock(); system.git.return_value = b""

        def selected(hint):
            plan = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertEqual(plan["execution_status"], "READY", plan)
            hosts = {c.get("component") for c in plan["commands"] if c["kind"] in ("host", "legacy_integration")}
            extended = {c["component"] for c in plan["commands"] if c.get("layer") == "extended"}
            return plan, hosts, extended

        for hint in (path, "tests/fixtures/scroll_performance.lua"):
            plan, hosts, extended = selected(hint)
            self.assertEqual(hosts, {owner, "extended.startup"} |
                             ({"integration.scroll_surfaces", "integration.scroll_revocation", "integration.scroll_ownership"} if hint.endswith("fixtures/scroll_performance.lua") else set()))
            self.assertEqual(extended, {"extended.startup"})
            self.assertEqual({risk["id"] for risk in plan["required_extended"]}, {"display_ownership"})
            self.assertTrue(plan["extended_approval"]["required"])
        for hint in ("tests/fixtures/viewport_scroll.lua", "tests/fixtures/viewport_runtime.lua",
                     "tests/fixtures/viewport_widgets.lua", "tests/fixtures/viewport_accounts.lua",
                     "CraftArmy/Dashboard.lua", "CraftArmy/Collectors.lua"):
            plan, hosts, extended = selected(hint)
            self.assertIn(owner, hosts, hint)
            self.assertEqual(extended, {"extended.startup"} if hint.endswith("viewport_scroll.lua") else
                             {"extended.startup", "extended.core_validation", "extended.core_oversized"})
            self.assertTrue(plan["extended_approval"]["required"])
        for hint in ("tests/fixtures/collection_continuity.lua", "CraftArmy/Commands.lua",
                     "tests/integration/test_native_repair.lua"):
            _, hosts, _ = selected(hint)
            self.assertNotIn(owner, hosts, hint)
        self.assertIn(owner, catalog["retirements"]["tests/scroll_performance.lua"]["replacements"])
        self.assertNotIn("fixture.scroll", components)
        system.git.reset_mock()
        for profile in ("full", "integration"):
            plan = self.runner.plan(root, profile, _system=system)
            self.assertEqual(plan["execution_status"], "READY")
            self.assertIn(path, [c["path"] for c in plan["commands"] if c["kind"] == "host"])
            self.assertNotIn("tests/scroll_performance.lua", [c["path"] for c in plan["commands"]])
            self.assertFalse(any(c.get("layer") == "extended" for c in plan["commands"]))
            self.assertFalse(plan["extended_approval"]["required"])
        system.git.assert_not_called()

    def test_s02_scroll_surfaces_actual_edges_discovery_risks_and_isolation(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        owner = "integration.scroll_surfaces"
        path = "tests/integration/test_scroll_surfaces.lua"
        self.assertEqual(components[owner], {
            "paths": [path], "dependencies": ["validation.host", "support.scroll_performance",
                                             "support.viewport_surface"], "kind": "fixture"})
        self.assertEqual({key for key, value in components.items()
                          if "support.scroll_performance" in value["dependencies"]},
                          {"integration.scroll_budgets", owner, "integration.scroll_revocation", "integration.scroll_ownership"})
        for side in ("triggers", "suites"):
            self.assertIn(owner, catalog["extended_risks"]["display_ownership"][side])
            for risk in ("saved_data", "collection_continuity"):
                self.assertNotIn(owner, catalog["extended_risks"][risk][side])
        system = mock.Mock(); system.git.return_value = b""

        def selected(hint):
            plan = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertEqual(plan["execution_status"], "READY", plan)
            hosts = {c.get("component") for c in plan["commands"]
                     if c["kind"] in ("host", "legacy_integration")}
            extended = {c["component"] for c in plan["commands"] if c.get("layer") == "extended"}
            return plan, hosts, extended

        plan, hosts, extended = selected(path)
        self.assertEqual(hosts, {owner, "extended.startup"})
        self.assertEqual(extended, {"extended.startup"})
        self.assertEqual({risk["id"] for risk in plan["required_extended"]}, {"display_ownership"})
        for hint in ("tests/fixtures/scroll_performance.lua", "tests/fixtures/viewport_scroll.lua"):
            plan, hosts, extended = selected(hint)
            self.assertIn(owner, hosts)
            self.assertIn("integration.scroll_budgets", hosts)
            self.assertEqual(extended, {"extended.startup"})
            self.assertTrue(plan["extended_approval"]["required"])
        for hint in ("tests/fixtures/viewport_surface.lua", "tests/fixtures/viewport_runtime.lua",
                     "tests/fixtures/viewport_widgets.lua", "tests/fixtures/viewport_accounts.lua",
                     "CraftArmy/Dashboard.lua", "CraftArmy/Collectors.lua"):
            plan, hosts, extended = selected(hint)
            self.assertIn(owner, hosts, hint)
            self.assertEqual(extended, {"extended.startup"} if hint.endswith("viewport_surface.lua") else
                             {"extended.startup", "extended.core_validation", "extended.core_oversized"})
            self.assertTrue(plan["extended_approval"]["required"])
        for hint in ("tests/fixtures/collection_continuity.lua", "CraftArmy/Commands.lua",
                     "tests/integration/test_scroll_budgets.lua", "tests/integration/test_native_repair.lua"):
            _, hosts, _ = selected(hint)
            self.assertNotIn(owner, hosts, hint)
        system.git.reset_mock()
        for profile in ("full", "integration"):
            plan = self.runner.plan(root, profile, _system=system)
            self.assertEqual(plan["execution_status"], "READY")
            command = next(c for c in plan["commands"] if c.get("component") == owner)
            self.assertEqual(command["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
            self.assertNotIn("tests/scroll_performance.lua", [c["path"] for c in plan["commands"]])
            self.assertFalse(any(c.get("layer") == "extended" for c in plan["commands"]))
            self.assertFalse(plan["extended_approval"]["required"])
        system.git.assert_not_called()

    def test_s03_scroll_revocation_exact_edges_discovery_fanout_and_risks(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        owner = "integration.scroll_revocation"
        path = "tests/integration/test_scroll_revocation.lua"
        self.assertEqual(catalog["components"][owner], {
            "paths": [path], "dependencies": ["validation.host", "support.scroll_performance"],
            "kind": "fixture"})
        siblings = {"integration.scroll_budgets", "integration.scroll_surfaces", owner, "integration.scroll_ownership"}
        self.assertEqual({key for key, value in catalog["components"].items()
                          if "support.scroll_performance" in value["dependencies"]}, siblings)
        for side in ("triggers", "suites"):
            self.assertIn(owner, catalog["extended_risks"]["display_ownership"][side])
            for risk in ("saved_data", "collection_continuity"):
                self.assertNotIn(owner, catalog["extended_risks"][risk][side])
        system = mock.Mock(); system.git.return_value = b""

        def selected(hint):
            plan = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertEqual(plan["execution_status"], "READY", plan)
            hosts = {c.get("component") for c in plan["commands"]
                     if c["kind"] in ("host", "legacy_integration")}
            extended = {c["component"] for c in plan["commands"] if c.get("layer") == "extended"}
            return plan, hosts, extended

        for hint, expected in ((path, {owner, "extended.startup"}),
                               ("tests/fixtures/scroll_performance.lua", siblings | {"extended.startup"})):
            plan, hosts, extended = selected(hint)
            self.assertEqual(hosts, expected)
            self.assertEqual(extended, {"extended.startup"})
            self.assertEqual({risk["id"] for risk in plan["required_extended"]}, {"display_ownership"})
            self.assertTrue(plan["extended_approval"]["required"])
        for hint in ("tests/fixtures/viewport_scroll.lua", "tests/fixtures/viewport_runtime.lua",
                     "tests/fixtures/viewport_widgets.lua", "tests/fixtures/viewport_accounts.lua",
                     "CraftArmy/Dashboard.lua", "CraftArmy/Collectors.lua"):
            plan, hosts, extended = selected(hint)
            self.assertTrue(siblings <= hosts, hint)
            self.assertEqual(extended, {"extended.startup"} if hint.endswith("viewport_scroll.lua") else
                             {"extended.startup", "extended.core_validation", "extended.core_oversized"})
            self.assertTrue(plan["extended_approval"]["required"])
        for hint in ("tests/fixtures/collection_continuity.lua", "tests/fixtures/viewport_surface.lua",
                     "CraftArmy/Commands.lua", "tests/integration/test_scroll_budgets.lua",
                     "tests/integration/test_scroll_surfaces.lua", "tests/integration/test_native_repair.lua"):
            _, hosts, _ = selected(hint)
            self.assertNotIn(owner, hosts, hint)
        self.assertIn(owner, catalog["retirements"]["tests/scroll_performance.lua"]["replacements"])
        system.git.reset_mock()
        for profile in ("full", "integration"):
            plan = self.runner.plan(root, profile, _system=system)
            self.assertEqual(plan["execution_status"], "READY")
            command = next(c for c in plan["commands"] if c.get("component") == owner)
            self.assertEqual(command["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
            self.assertNotIn("tests/scroll_performance.lua", [c["path"] for c in plan["commands"]])
            self.assertFalse(any(c.get("layer") == "extended" for c in plan["commands"]))
            self.assertFalse(plan["extended_approval"]["required"])
        system.git.assert_not_called()

    def test_s04_scroll_ownership_exact_edges_discovery_fanout_and_isolation(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        owner = "integration.scroll_ownership"
        path = "tests/integration/test_scroll_ownership.lua"
        self.assertEqual(catalog["components"][owner], {
            "paths": [path], "dependencies": ["validation.host", "support.scroll_performance"],
            "kind": "fixture"})
        siblings = {"integration.scroll_budgets", "integration.scroll_surfaces",
                    "integration.scroll_revocation", owner}
        self.assertEqual({key for key, value in catalog["components"].items()
                          if "support.scroll_performance" in value["dependencies"]}, siblings)
        for side in ("triggers", "suites"):
            self.assertIn(owner, catalog["extended_risks"]["display_ownership"][side])
            for risk in ("saved_data", "collection_continuity"):
                self.assertNotIn(owner, catalog["extended_risks"][risk][side])
        system = mock.Mock(); system.git.return_value = b""

        def selected(hint):
            plan = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertEqual(plan["execution_status"], "READY", plan)
            hosts = {c.get("component") for c in plan["commands"]
                     if c["kind"] in ("host", "legacy_integration")}
            extended = {c["component"] for c in plan["commands"] if c.get("layer") == "extended"}
            return plan, hosts, extended

        for hint, expected in ((path, {owner, "extended.startup"}),
                               ("tests/fixtures/scroll_performance.lua", siblings | {"extended.startup"})):
            plan, hosts, extended = selected(hint)
            self.assertEqual(hosts, expected)
            self.assertEqual(extended, {"extended.startup"})
            self.assertEqual({risk["id"] for risk in plan["required_extended"]}, {"display_ownership"})
            self.assertTrue(plan["extended_approval"]["required"])
        for hint in ("tests/fixtures/viewport_scroll.lua", "tests/fixtures/viewport_runtime.lua",
                     "tests/fixtures/viewport_widgets.lua", "tests/fixtures/viewport_accounts.lua",
                     "CraftArmy/Dashboard.lua", "CraftArmy/Collectors.lua"):
            plan, hosts, extended = selected(hint)
            self.assertTrue(siblings <= hosts, hint)
            self.assertEqual(extended, {"extended.startup"} if hint.endswith("viewport_scroll.lua") else
                             {"extended.startup", "extended.core_validation", "extended.core_oversized"})
            self.assertTrue(plan["extended_approval"]["required"])
        for hint in ("tests/fixtures/collection_continuity.lua", "tests/fixtures/viewport_surface.lua",
                     "CraftArmy/Commands.lua", "tests/integration/test_scroll_budgets.lua",
                     "tests/integration/test_scroll_surfaces.lua", "tests/integration/test_scroll_revocation.lua",
                     "tests/integration/test_native_repair.lua"):
            _, hosts, _ = selected(hint)
            self.assertNotIn(owner, hosts, hint)
        self.assertIn(owner, catalog["retirements"]["tests/scroll_performance.lua"]["replacements"])
        self.assertNotIn("fixture.scroll", catalog["components"])
        system.git.reset_mock()
        for profile in ("full", "integration"):
            plan = self.runner.plan(root, profile, _system=system)
            self.assertEqual(plan["execution_status"], "READY")
            command = next(c for c in plan["commands"] if c.get("component") == owner)
            self.assertEqual(command["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
            self.assertEqual(command["layer"], "integration")
            self.assertNotIn("tests/scroll_performance.lua", [c["path"] for c in plan["commands"]])
            self.assertFalse(any(c.get("layer") == "extended" for c in plan["commands"]))
            self.assertFalse(plan["extended_approval"]["required"])
        system.git.assert_not_called()

    def test_s05_scroll_handoff_real_collector_edges_exact_selection_and_isolation(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        owner = "integration.scroll_handoff"
        path = "tests/integration/test_scroll_handoff.lua"
        self.assertEqual(components[owner], {
            "paths": [path], "dependencies": ["validation.host", "support.collection_continuity",
                                             "support.viewport_widgets", "support.viewport_runtime"],
            "kind": "fixture"})
        self.assertEqual({key for key, value in components.items()
                          if "support.collection_continuity" in value["dependencies"]},
                         {"fixture.collection", "fixture.fontstring", "fixture.diff",
                          "fixture.transactions", "fixture.cache",
                           "integration.viewport_runtime", "integration.native_collection", owner})
        for side in ("triggers", "suites"):
            for risk in ("display_ownership", "collection_continuity"):
                self.assertIn(owner, catalog["extended_risks"][risk][side])
            self.assertNotIn(owner, catalog["extended_risks"]["saved_data"][side])
        siblings = {"integration.scroll_budgets", "integration.scroll_surfaces",
                    "integration.scroll_revocation", "integration.scroll_ownership"}
        system = mock.Mock(); system.git.return_value = b""

        def selected(hint):
            plan = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertEqual(plan["execution_status"], "READY", plan)
            hosts = {c.get("component") for c in plan["commands"]
                     if c["kind"] in ("host", "legacy_integration")}
            extended = {c["component"] for c in plan["commands"] if c.get("layer") == "extended"}
            return plan, hosts, extended

        plan, hosts, extended = selected(path)
        self.assertEqual(hosts, {owner, "extended.startup"})
        self.assertEqual(extended, {"extended.startup"})
        self.assertEqual({r["id"] for r in plan["required_extended"]},
                         {"display_ownership", "collection_continuity"})
        self.assertTrue(plan["extended_approval"]["required"])
        collector = {"fixture.collection", "fixture.fontstring", "fixture.diff",
                     "fixture.transactions", "fixture.cache",
                     "integration.viewport_runtime", "integration.native_collection", owner, "extended.startup"}
        for hint in ("tests/fixtures/collection_continuity.lua", "tests/fixtures/profession_expansion.lua"):
            plan, hosts, extended = selected(hint)
            self.assertEqual(hosts, collector | ({"fixture.expansion"} if "profession_expansion" in hint else set()))
            self.assertEqual(extended, {"extended.startup"})
            self.assertEqual({r["id"] for r in plan["required_extended"]},
                             {"display_ownership", "collection_continuity"})
            self.assertTrue(plan["extended_approval"]["required"])
        for hint in ("tests/fixtures/scroll_performance.lua", "tests/fixtures/viewport_scroll.lua"):
            plan, hosts, extended = selected(hint)
            self.assertEqual(hosts & (siblings | {owner}), siblings)
            self.assertEqual(extended, {"extended.startup"})
            self.assertTrue(plan["extended_approval"]["required"])
        all_extended = {"extended.startup", "extended.core_validation", "extended.core_oversized"}
        for hint in ("tests/fixtures/viewport_runtime.lua", "tests/fixtures/viewport_widgets.lua",
                     "CraftArmy/Dashboard.lua", "CraftArmy/Collectors.lua", "CraftArmy/Commands.lua"):
            plan, hosts, extended = selected(hint)
            self.assertEqual(hosts & (siblings | {owner}),
                             {owner} if hint == "CraftArmy/Commands.lua" else siblings | {owner})
            self.assertEqual(extended, all_extended)
            risks = {"display_ownership", "collection_continuity", "saved_data", "profession_evidence"}
            self.assertEqual({r["id"] for r in plan["required_extended"]}, risks)
            self.assertTrue(plan["extended_approval"]["required"])
        for hint in ("tests/fixtures/viewport_accounts.lua", "tests/fixtures/viewport_surface.lua",
                     "tests/fixtures/viewport_native.lua", "tests/integration/test_native_repair.lua",
                     "tests/collection_continuity.lua",
                     "tests/integration/test_scroll_budgets.lua"):
            _, hosts, _ = selected(hint)
            self.assertNotIn(owner, hosts, hint)
        self.assertIn(owner, catalog["retirements"]["tests/scroll_performance.lua"]["replacements"])
        self.assertNotIn("fixture.scroll", components)
        system.git.reset_mock()
        for profile in ("full", "integration"):
            plan = self.runner.plan(root, profile, _system=system)
            self.assertEqual(plan["execution_status"], "READY")
            command = next(c for c in plan["commands"] if c.get("component") == owner)
            self.assertEqual(command["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
            self.assertEqual(command["layer"], "integration")
            self.assertNotIn("tests/scroll_performance.lua", [c["path"] for c in plan["commands"]])
            self.assertFalse(any(c.get("layer") == "extended" for c in plan["commands"]))
            self.assertFalse(plan["extended_approval"]["required"])
        system.git.assert_not_called()

    def test_retired_scroll_performance_hint_and_deleted_union_select_all_five_and_both_risks(self):
        root = SCRIPT.parent.parent
        retired = "tests/scroll_performance.lua"
        evidence = "docs/references/test-categorisation.md#s01s05-scroll-performance-retirement"
        replacements = {"integration.scroll_" + part: "tests/integration/test_scroll_" + part + ".lua"
                        for part in ("budgets", "surfaces", "revocation", "ownership", "handoff")}
        catalog = self.runner.load_catalog(root)
        retirement = catalog["retirements"][retired]
        self.assertEqual(retirement, {"replacements": list(replacements), "evidence": evidence})
        self.assertFalse((root / retired).exists())
        self.assertNotIn("fixture.scroll", catalog["components"])
        for component in catalog["components"].values():
            self.assertNotIn(retired, component["paths"])
            self.assertNotIn("fixture.scroll", component["dependencies"])
        for risk in catalog["extended_risks"].values():
            self.assertNotIn("fixture.scroll", risk["triggers"])
            self.assertNotIn("fixture.scroll", risk["suites"])
        for side in ("triggers", "suites"):
            for owner in replacements:
                self.assertEqual(catalog["extended_risks"]["display_ownership"][side].count(owner), 1)
                self.assertEqual(catalog["extended_risks"]["collection_continuity"][side].count(owner),
                                 int(owner == "integration.scroll_handoff"))
                self.assertNotIn(owner, catalog["extended_risks"]["saved_data"][side])
        changed = (retired + "\0").encode()
        direct = replacements["integration.scroll_handoff"]
        scenarios = (
            ("hint", (b"", b"", b""), (retired,), [retired]),
            ("staged-deletion", (changed, b"", b""), (), [retired]),
            ("unstaged-deletion", (b"", changed, b""), (), [retired]),
            ("both-deletions", (changed, changed, b""), (), [retired]),
            ("overlapping-hints", (changed, changed, b""), (retired, retired), [retired]),
            ("deleted-and-direct", (changed, b"", (direct + "\0").encode()), (), sorted([retired, direct])),
        )
        original = self.runner.input_stream
        def safe(path):
            self.assertNotEqual(path.relative_to(root).as_posix(), retired,
                                "retired source must never be opened")
            return original(path)
        with mock.patch.object(self.runner, "input_stream", side_effect=safe):
            for name, inventory, hints, changes in scenarios:
                with self.subTest(inventory=name):
                    system = mock.Mock(); system.git.side_effect = inventory
                    selected = self.runner.plan(root, "affected", hints, _system=system)
                    self.assertEqual(selected["execution_status"], "READY", selected)
                    self.assertEqual(selected["changes"], changes)
                    self.assertEqual(len(system.git.call_args_list), 3)
                    self.assertIn({"path": retired, **retirement}, selected["retirements"])
                    hosts = {c["component"]: c for c in selected["commands"] if c["kind"] == "host"}
                    self.assertEqual(set(hosts), set(replacements) | {"extended.startup"})
                    self.assertFalse(any(c["kind"] == "legacy_integration" for c in selected["commands"]))
                    for owner, path in replacements.items():
                        self.assertEqual(hosts[owner]["layer"], "integration")
                        self.assertEqual(hosts[owner]["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
                        self.assertTrue(any(retired + " -> retirement:" + evidence in reason
                                            and "dependent:" + owner in reason for reason in hosts[owner]["reasons"]))
                    self.assertEqual({r["id"] for r in selected["required_extended"]},
                                     {"display_ownership", "collection_continuity"})
                    for risk in selected["required_extended"]:
                        self.assertEqual(risk["extended_only_suites"], ["extended.startup"])
                        self.assertTrue(any("mandatory-extended:extended.startup" in reason
                                            and risk["id"] in reason for reason in hosts["extended.startup"]["reasons"]))
                    self.assertTrue(selected["extended_approval"]["required"])
                    self.assertIn("UNKNOWN", selected["extended_approval"]["estimate"])
                    self.assertNotIn(retired, selected["lua_paths"])
                    self.assertFalse(any(c["path"] == retired for c in selected["commands"]))
            system = mock.Mock(); system.git.return_value = b""
            for profile in ("full", "integration", "unit"):
                selected = self.runner.plan(root, profile, [retired], _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                hosts = {c.get("component") for c in selected["commands"] if c["kind"] == "host"}
                self.assertEqual(hosts & set(replacements), set() if profile == "unit" else set(replacements))
                self.assertFalse(any(c.get("layer") == "extended" or c["path"] == retired
                                     for c in selected["commands"]))
                self.assertFalse(selected["extended_approval"]["required"])
                if profile == "full":
                    self.assertTrue({"parse:" + p for p in replacements.values()}
                                    <= {c["id"] for c in selected["commands"]})
                    self.assertIn("parse:tests/fixtures/scroll_performance.lua",
                                  {c["id"] for c in selected["commands"]})
            system.git.assert_not_called()

    def test_scroll_retirement_refuses_each_missing_replacement_and_empty_mapping(self):
        root = SCRIPT.parent.parent
        retired = "tests/scroll_performance.lua"
        catalog = self.runner.load_catalog(root)
        replacements = catalog["retirements"][retired]["replacements"]
        system = mock.Mock(); system.git.return_value = b""
        original = self.runner.input_stream
        for owner in replacements:
            missing = catalog["components"][owner]["paths"][0]
            def unavailable(path):
                if path.relative_to(root).as_posix() == missing:
                    raise self.runner.Blocked("synthetic missing replacement: " + missing)
                return original(path)
            with self.subTest(owner=owner), mock.patch.object(self.runner, "input_stream", side_effect=unavailable):
                for profile in ("affected", "full"):
                    plan = self.runner.plan(root, profile, [retired], _system=system)
                    self.assertEqual(plan["execution_status"], "BLOCKED")
                    self.assertIn("synthetic missing replacement: " + missing, plan["reasons"][0])
                    self.assertEqual(plan["commands"], [])
        catalog["retirements"][retired]["replacements"] = []
        plan = self.runner.plan(root, "affected", [retired], _catalog=catalog, _system=system)
        self.assertEqual(plan["execution_status"], "BLOCKED")
        self.assertIn("invalid retirement replacements", plan["reasons"][0])
        self.assertEqual(plan["commands"], [])

    def test_b27_knowledge_exact_edges_normal_profiles_and_affected_approval(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        support = "support.knowledge_native"
        u, l, s = "unit.knowledge_native", "integration.knowledge_lifecycle", "integration.knowledge_storage"
        paths = {u: "tests/unit/test_knowledge_native.lua",
                 l: "tests/integration/test_knowledge_lifecycle.lua",
                 s: "tests/integration/test_knowledge_storage.lua"}
        self.assertEqual(components[support], {
            "paths": ["tests/fixtures/knowledge_native.lua"], "dependencies": [], "kind": "support"})
        for owner, path in paths.items():
            dependencies = ["validation.host", support, "support.core_validation"]
            dependencies += (["ca.core", "ca.data", "ca.knowledge"] if owner == u else
                             ["support.viewport_runtime", "support.viewport_widgets"])
            if owner == s:
                dependencies.append("support.viewport_accounts")
            self.assertEqual(components[owner], {
                "paths": [path], "dependencies": dependencies, "kind": "fixture"})
            for risk, members in (("profession_evidence", {u, l, s}), ("saved_data", {l, s}),
                                  ("collection_continuity", {l}), ("display_ownership", {l})):
                for side in ("triggers", "suites"):
                    self.assertEqual(catalog["extended_risks"][risk][side].count(owner),
                                     int(owner in members))
        self.assertEqual({key for key, value in components.items()
                          if support in value["dependencies"]}, set(paths))
        self.assertEqual(len(catalog["extended_risks"]), 8)
        self.assertEqual(set(catalog["retirements"]), {
            "tests/cooking_enchant.lua", "tests/startup_recovery.lua",
            "tests/legacy_ready_scroll.lua", "tests/scroll_performance.lua", "tests/native_viewport.lua"})
        self.assertIn("ca.selftests", components["ca.commands"]["dependencies"])
        self.assertIn("ca.commands", components["ca.selftests"]["dependencies"])
        self.assertEqual(components["fixture.dashboard"]["dependencies"],
                         ["ca.selftests", "ca.commands", "ca.packaging"])
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("unit", "integration", "full", "extended"):
            plan = self.runner.plan(root, profile, _system=system)
            self.assertEqual(plan["execution_status"], "READY", plan)
            hosts = {c["component"]: c for c in plan["commands"] if c["kind"] == "host"}
            expected = {u} if profile == "unit" else {l, s} if profile == "integration" else set(paths)
            self.assertEqual(set(hosts) & set(paths), expected)
            for owner in expected:
                self.assertEqual(hosts[owner]["requested_argv"], ["lua5.1", "tests/run_profile.lua", paths[owner]])
                self.assertEqual(hosts[owner]["layer"], owner.split(".")[0])
            self.assertEqual(plan["extended_approval"]["required"], profile == "extended")
            self.assertTrue(set(paths.values()) | {"tests/fixtures/knowledge_native.lua"} <= set(plan["lua_paths"]))
            if profile == "full":
                self.assertTrue({"parse:" + p for p in paths.values()} |
                                {"parse:tests/fixtures/knowledge_native.lua"} <=
                                {c["id"] for c in plan["commands"]})
        system.git.assert_not_called()
        all_e = {"extended.startup", "extended.core_validation", "extended.core_oversized"}
        cases = [
            (paths[u], {u}, set(), {"profession_evidence"}),
            (paths[l], {l}, all_e, {"profession_evidence", "saved_data", "collection_continuity", "display_ownership"}),
            (paths[s], {s}, all_e - {"extended.startup"}, {"profession_evidence", "saved_data"}),
            ("tests/fixtures/knowledge_native.lua", set(paths), all_e,
             {"profession_evidence", "saved_data", "collection_continuity", "display_ownership"}),
        ]
        for hint, normal, extended, risks in cases:
            with self.subTest(hint=hint):
                plan = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(plan["execution_status"], "READY", plan)
                hosts = {c["component"]: c for c in plan["commands"] if c["kind"] == "host"}
                self.assertEqual(set(hosts), normal | extended)
                self.assertFalse(any(c["kind"] == "legacy_integration" for c in plan["commands"]))
                self.assertEqual({r["id"] for r in plan["required_extended"]}, risks)
                self.assertEqual(plan["extended_approval"]["required"], bool(extended))
                for owner in normal:
                    component = support if hint.endswith("fixtures/knowledge_native.lua") else owner
                    self.assertIn(hint + " -> " + component + " -> dependent:" + owner,
                                  hosts[owner]["reasons"])
                for owner in extended:
                    self.assertTrue(any("mandatory-extended:" + owner in reason
                                        for reason in hosts[owner]["reasons"]))
        # Actual reverse source/support edges; no Commands or embedded-owner acquisition.
        for hint, expected in (
                ("CraftArmy/Core.lua", set(paths)), ("CraftArmy/Data.lua", set(paths)),
                ("CraftArmy/Knowledge.lua", set(paths)),
                ("tests/fixtures/core_validation.lua", set(paths)),
                ("tests/fixtures/viewport_runtime.lua", {l, s}),
                ("tests/fixtures/viewport_widgets.lua", {l, s}),
                ("tests/fixtures/viewport_accounts.lua", {s}),
                ("CraftArmy/Collectors.lua", {l, s}), ("CraftArmy/Dashboard.lua", {l, s}),
                ("CraftArmy/Commands.lua", set()), ("CraftArmy/SelfTests.lua", set()),
                ("tests/dashboard.lua", set()), ("tests/fixtures/legacy_viewport.lua", set()),
                ("tests/fixtures/scroll_performance.lua", set())):
            plan = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertEqual(plan["execution_status"], "READY", plan)
            owners = {c.get("component") for c in plan["commands"] if c["kind"] == "host"}
            self.assertEqual(owners & set(paths), expected, hint)
        for path in paths.values():
            source = (root / path).read_text()
            for forbidden in ("SelfTests.lua", "Commands.lua", "legacy_viewport.lua", "debug.getupvalue",
                              "string.dump", "io.open"):
                self.assertNotIn(forbidden, source)
        unit = (root / paths[u]).read_text()
        self.assertIn('{ "Core", "Data", "Knowledge" }', unit)
        for owner in (l, s):
            source = (root / paths[owner]).read_text()
            self.assertIn("Runtime.Modules()", source)
        self.assertIn("Accounts.K09Packs(ns, lu.assertEquals)", (root / paths[s]).read_text())

    def test_embedded_native_seed_real_consumer_profiles_and_affected_edges(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        owner, path = "integration.embedded_native_seed", "tests/integration/test_embedded_native_seed.lua"
        self.assertEqual(catalog["components"][owner], {
            "paths": [path], "kind": "fixture", "dependencies": [
                "validation.host", "support.viewport_runtime", "support.core_validation",
                "support.viewport_accounts", "ca.selftests"]})
        for risk, value in catalog["extended_risks"].items():
            for side in ("triggers", "suites"):
                self.assertEqual(value[side].count(owner), int(risk in ("saved_data", "profession_evidence")))
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("full", "integration", "unit", "extended"):
            selected = self.runner.plan(root, profile, _system=system)
            self.assertEqual(selected["execution_status"], "READY", selected)
            hosts = [c for c in selected["commands"] if c.get("component") == owner]
            self.assertEqual(len(hosts), int(profile != "unit"))
            if hosts:
                self.assertEqual(hosts[0]["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
                self.assertEqual(hosts[0]["layer"], "integration")
            self.assertIn(path, selected["lua_paths"])
            if profile == "full":
                self.assertIn("parse:" + path, {c["id"] for c in selected["commands"]})
            self.assertEqual(selected["extended_approval"]["required"], profile == "extended")
        system.git.assert_not_called()
        direct = self.runner.plan(root, "affected", [path], _system=system)
        hosts = {c["component"]: c for c in direct["commands"] if c["kind"] == "host"}
        extended = {"extended.core_validation", "extended.core_oversized"}
        self.assertEqual(set(hosts), {owner} | extended)
        self.assertFalse(any(c["kind"] == "legacy_integration" for c in direct["commands"]))
        self.assertIn(path + " -> " + owner + " -> dependent:" + owner, hosts[owner]["reasons"])
        self.assertEqual({r["id"] for r in direct["required_extended"]}, {"saved_data", "profession_evidence"})
        self.assertTrue(direct["extended_approval"]["required"])
        for component in extended:
            self.assertTrue(any("mandatory-extended:" + component in r for r in hosts[component]["reasons"]))
        for hint, component in (
                ("CraftArmy/SelfTests.lua", "ca.selftests"), ("CraftArmy/Commands.lua", "ca.commands"),
                ("CraftArmy/Core.lua", "ca.core"), ("CraftArmy/Collectors.lua", "ca.collectors"),
                ("tests/fixtures/core_validation.lua", "support.core_validation"),
                ("tests/fixtures/viewport_runtime.lua", "support.viewport_runtime"),
                ("tests/fixtures/viewport_accounts.lua", "support.viewport_accounts")):
            selected = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertEqual(selected["execution_status"], "READY", selected)
            entry = next(c for c in selected["commands"] if c.get("component") == owner)
            self.assertIn(hint + " -> " + component + " -> dependent:" + owner, entry["reasons"])
            self.assertTrue(selected["extended_approval"]["required"])
        for hint in ("tests/unit/test_knowledge_native.lua", "tests/integration/test_knowledge_lifecycle.lua",
                     "tests/integration/test_knowledge_storage.lua", "tests/fixtures/knowledge_native.lua"):
            selected = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertNotIn(owner, {c.get("component") for c in selected["commands"]})
        source = (root / path).read_text()
        self.assertIn('loadfile("CraftArmy/SelfTests.lua")', source)
        self.assertIn("ns.SelfTests.Run({ entry })", source)
        self.assertIn("ns.SelfTests.NewRunner({ entry })", source)
        for forbidden in ("debug.getupvalue", "string.dump", "io.open", "read_text", "git show"):
            self.assertNotIn(forbidden, source)
        embedded = (root / "CraftArmy/SelfTests.lua").read_text()
        self.assertIn("local function scanNativeSeed()", embedded)
        self.assertIn("scanNativeSeed()", embedded)
        self.assertNotIn('oldCase("K09 combined', embedded)
        self.assertNotRegex(embedded, r'case\("K09')
        self.assertNotIn("tests/fixtures/", embedded)

    def test_g02_real_producers_source_closure_and_affected_owner_isolation(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        self.assertEqual(components["support.profession_expansion"], {
            "paths": ["tests/fixtures/profession_expansion.lua"], "kind": "support",
            "dependencies": ["ca.core", "ca.data", "ca.storage", "ca.collectors", "ca.viewmodel"]})
        self.assertEqual(components["support.collection_continuity"], {
            "paths": ["tests/fixtures/collection_continuity.lua"], "kind": "support",
            "dependencies": ["support.profession_expansion", "support.viewport_runtime", "ca.commands"]})
        self.assertIn("ca.selftests", components["ca.commands"]["dependencies"])
        self.assertEqual(components["fixture.dashboard"]["dependencies"],
                         ["ca.selftests", "ca.commands", "ca.packaging"])
        collector = {"fixture.collection", "fixture.fontstring", "fixture.diff",
                     "fixture.transactions", "fixture.cache", "integration.viewport_runtime",
                      "integration.scroll_handoff", "integration.native_collection"}
        system = mock.Mock(); system.git.return_value = b""
        expected = {
            "tests/fixtures/profession_expansion.lua": collector | {"fixture.expansion", "extended.startup"},
            "tests/fixtures/collection_continuity.lua": collector | {"extended.startup"},
            "tests/profession_expansion.lua": {"fixture.expansion"},
            "tests/collection_continuity.lua": {"fixture.collection"},
            "tests/fixtures/viewport_accounts.lua": {
                   "integration.embedded_native_seed",
                   "integration.knowledge_storage",
                   "fixture.diff", "fixture.transactions", "fixture.cache", "integration.scroll_budgets", "integration.scroll_surfaces", "integration.scroll_revocation", "integration.scroll_ownership",
                 "fixture.setter", "integration.ready_scrolling", "integration.legacy_scroll_budgets",
                  "integration.legacy_scroll_surfaces", "integration.legacy_scroll_admission", "integration.legacy_scroll_ownership",
                 "integration.viewport_fixtures", "integration.viewport_runtime", "integration.storage_batch", "integration.storage_migration",
                  "integration.dashboard_redraw", "integration.dashboard_scroll_queue", "integration.dashboard_native_ui",
                  "integration.dashboard_cleanup",
                  "integration.native_input", "integration.native_publication", "integration.native_repair",
                  "integration.native_tool_letters",
                  "integration.native_movement", "integration.native_scheduling",
                  "integration.native_qualification", "integration.native_surfaces",
                  "integration.native_lifecycle", "integration.native_containment", "integration.native_collection",
                "extended.core_validation", "extended.core_oversized", "extended.startup"},
        }
        for path, owners in expected.items():
            with self.subTest(path=path):
                selected = self.runner.plan(root, "affected", [path], _system=system)
                self.assertEqual(selected["execution_status"], "READY", selected)
                self.assertEqual({c.get("component") for c in selected["commands"]
                                  if c["kind"] in ("host", "legacy_integration")}, owners)
                self.assertEqual(selected["extended_approval"]["required"], path.startswith("tests/fixtures/"))
        for owner in collector:
            self.assertFalse({"fixture.expansion", "fixture.collection"} &
                             set(components[owner]["dependencies"]), owner)
        for owner in ("support.viewport_runtime", "support.viewport_native"):
            self.assertFalse({"ca.selftests", "ca.commands"} & set(components[owner]["dependencies"]))
        for owner in ("fixture.refresh", "fixture.completion", "fixture.gathering"):
            self.assertFalse({"ca.selftests", "ca.commands", "ca.packaging"} &
                             set(components[owner]["dependencies"]))
        self.assertIn("ca.commands", components["fixture.expansion"]["dependencies"])
        self.assertIn("support.viewport_accounts", components["support.viewport_scroll"]["dependencies"])
        for path in (root / "tests").rglob("*.lua"):
            source = path.read_text()
            for detached in ("tests/profession_expansion.lua", "tests/collection_continuity.lua"):
                self.assertNotIn(detached, source, str(path))
        for fixture in ("viewport_runtime", "viewport_native", "viewport_scroll",
                        "viewport_accounts", "profession_expansion", "collection_continuity"):
            source = (root / "tests/fixtures" / (fixture + ".lua")).read_text()
            self.assertNotIn("CraftArmy/SelfTests.lua", source)
            self.assertNotIn("SelfTests.cases", source)
            self.assertNotIn("SeedFromEmbeddedK09", source)
        self.assertIn("SelfTests.Run", (root / "tests/dashboard.lua").read_text())

    def test_legacy_viewport_support_has_real_edges_and_setter_is_detached(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        self.assertEqual(components["support.legacy_viewport"], {
            "paths": ["tests/fixtures/legacy_viewport.lua"], "kind": "support",
            "dependencies": ["support.viewport_widgets", "support.viewport_accounts",
                             "support.viewport_surface", "ca.core", "ca.storage", "ca.data",
                             "ca.knowledge", "ca.collectors", "ca.evidence", "ca.details",
                             "ca.viewmodel", "ca.dashboard"]})
        self.assertEqual(components["fixture.setter"]["dependencies"], ["support.legacy_viewport"])
        self.assertIn("support.legacy_viewport", components["integration.viewport_fixtures"]["dependencies"])
        system = mock.Mock(); system.git.return_value = b""

        def selected(path):
            system.git.reset_mock()
            plan = self.runner.plan(root, "affected", [path], _system=system)
            self.assertEqual(plan["execution_status"], "READY")
            self.assertEqual(system.git.call_args_list, [
                mock.call(root, "diff", "--no-ext-diff", "--no-renames", "--name-only", "-z", "--cached", "HEAD", "--"),
                mock.call(root, "diff", "--no-ext-diff", "--no-renames", "--name-only", "-z", "--"),
                mock.call(root, "ls-files", "--others", "--exclude-standard", "-z"),
            ])
            return plan, {c.get("component") for c in plan["commands"]
                          if c["kind"] in ("host", "legacy_integration")}

        plan, owners = selected("tests/fixtures/legacy_viewport.lua")
        self.assertEqual(owners, {"fixture.setter", "integration.viewport_fixtures"})
        self.assertFalse(plan["extended_approval"]["required"])
        replacements = {"integration.legacy_scroll_" + part
                        for part in ("budgets", "surfaces", "admission", "ownership")}
        plan, owners = selected("tests/legacy_ready_scroll.lua")
        self.assertEqual(owners, replacements | {"extended.startup"})
        self.assertTrue(plan["extended_approval"]["required"])
        for support in ("viewport_widgets", "viewport_accounts", "viewport_surface"):
            _, owners = selected("tests/fixtures/" + support + ".lua")
            self.assertTrue(replacements | {"fixture.setter", "integration.viewport_fixtures"} <= owners)
            self.assertNotIn("fixture.legacy", owners)
            self.assertNotIn("support.legacy_viewport", owners)
        plan, owners = selected("CraftArmy/Dashboard.lua")
        self.assertTrue(replacements | {"fixture.setter", "integration.viewport_fixtures",
                         "extended.startup", "extended.core_validation", "extended.core_oversized"} <= owners)
        self.assertNotIn("fixture.legacy", owners)
        self.assertTrue(plan["extended_approval"]["required"])
        system.git.reset_mock()
        full = self.runner.plan(root, "full", _system=system)
        self.assertTrue(any(c.get("component") == "integration.viewport_fixtures"
                            and c["kind"] == "host" for c in full["commands"]))
        self.assertFalse(any(c.get("layer") == "extended" for c in full["commands"]))
        self.assertFalse(full["extended_approval"]["required"])
        self.assertIn("parse:tests/fixtures/legacy_viewport.lua", [c["id"] for c in full["commands"]])
        system.git.assert_not_called()
        unit = self.runner.plan(root, "unit", _system=system)
        self.assertFalse(any(c.get("component") == "integration.viewport_fixtures"
                             and c["kind"] == "host" for c in unit["commands"]))
        system.git.assert_not_called()

    def test_legacy_scroll_foundation_real_edges_normal_owner_and_complete_family_retirement(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        components = catalog["components"]
        owner = "integration.legacy_scroll_budgets"
        path = "tests/integration/test_legacy_scroll_budgets.lua"
        self.assertEqual(components["support.legacy_scroll"], {
            "paths": ["tests/fixtures/legacy_scroll.lua"], "kind": "support",
            "dependencies": ["support.viewport_runtime", "support.viewport_widgets",
                             "support.viewport_accounts", "support.viewport_surface"]})
        self.assertEqual(components["support.legacy_scroll_observer"], {
            "paths": ["tests/fixtures/legacy_scroll_observer.lua"], "kind": "support",
            "dependencies": ["support.legacy_scroll"]})
        self.assertEqual(components[owner], {
            "paths": [path], "kind": "fixture",
            "dependencies": ["validation.host", "support.legacy_scroll", "support.legacy_scroll_observer"]})
        risk = catalog["extended_risks"]["display_ownership"]
        self.assertIn(owner, risk["triggers"])
        self.assertIn(owner, risk["suites"])
        self.assertNotIn("fixture.legacy", components)
        self.assertNotIn("fixture.legacy", risk["suites"])
        self.assertEqual(catalog["retirements"]["tests/legacy_ready_scroll.lua"], {
            "replacements": ["integration.legacy_scroll_budgets", "integration.legacy_scroll_surfaces",
                             "integration.legacy_scroll_admission", "integration.legacy_scroll_ownership"],
            "evidence": "docs/references/test-categorisation.md#l01l04-legacy-scroll-replacement"})
        self.assertFalse((root / "tests/legacy_ready_scroll.lua").exists())
        self.assertNotIn("tests/fixtures/legacy_viewport.lua", catalog["retirements"])
        self.assertEqual(components["fixture.setter"]["dependencies"], ["support.legacy_viewport"])
        self.assertIn("support.legacy_viewport", components["integration.viewport_fixtures"]["dependencies"])
        for name in ("support.legacy_scroll", "support.legacy_scroll_observer"):
            self.assertNotIn("ca.commands", components[name]["dependencies"])
            self.assertNotIn("ca.selftests", components[name]["dependencies"])
        for name, component in components.items():
            self.assertNotIn("fixture.legacy", component["dependencies"])
            if name.startswith("ca."):
                self.assertNotIn("support.legacy_scroll", component["dependencies"])
                self.assertNotIn("support.legacy_scroll_observer", component["dependencies"])
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("unit", "integration", "full", "extended"):
            plan = self.runner.plan(root, profile, _system=system)
            self.assertEqual(plan["execution_status"], "READY", plan)
            hosts = {c.get("component"): c for c in plan["commands"] if c["kind"] == "host"}
            self.assertEqual(owner in hosts, profile != "unit")
            self.assertEqual(plan["extended_approval"]["required"], profile == "extended")
            if owner in hosts:
                self.assertEqual(hosts[owner]["layer"], "integration")
                self.assertEqual(hosts[owner]["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
        system.git.assert_not_called()
        for hint, component, expected in (
                (path, owner, {owner, "extended.startup"}),
                ("tests/fixtures/legacy_scroll.lua", "support.legacy_scroll",
                   {owner, "integration.legacy_scroll_surfaces", "integration.legacy_scroll_admission", "integration.legacy_scroll_ownership", "extended.startup"}),
                ("tests/fixtures/legacy_scroll_observer.lua", "support.legacy_scroll_observer",
                   {owner, "integration.legacy_scroll_surfaces", "integration.legacy_scroll_admission", "integration.legacy_scroll_ownership", "extended.startup"}),
                ("tests/fixtures/legacy_viewport.lua", "support.legacy_viewport",
                 {"fixture.setter", "integration.viewport_fixtures"})):
            with self.subTest(hint=hint):
                plan = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(plan["execution_status"], "READY", plan)
                hosts = {c.get("component"): c for c in plan["commands"]
                         if c["kind"] in ("host", "legacy_integration")}
                self.assertEqual(set(hosts), expected)
                self.assertEqual(plan["extended_approval"]["required"], owner in expected)
                target = owner if owner in expected else "fixture.setter"
                self.assertIn(hint + " -> " + component + " -> dependent:" + target, hosts[target]["reasons"])
        for support in ("viewport_runtime", "viewport_widgets", "viewport_accounts", "viewport_surface"):
            plan = self.runner.plan(root, "affected", ["tests/fixtures/" + support + ".lua"], _system=system)
            self.assertIn(owner, {c.get("component") for c in plan["commands"]})
        for hint in ("CraftArmy/Commands.lua", "CraftArmy/SelfTests.lua"):
            plan = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertNotIn(owner, {c.get("component") for c in plan["commands"]})

    def test_retired_legacy_scroll_hint_and_deleted_union_select_all_four_hosts_and_required_risk(self):
        root = SCRIPT.parent.parent
        retired = "tests/legacy_ready_scroll.lua"
        evidence = "docs/references/test-categorisation.md#l01l04-legacy-scroll-replacement"
        replacements = {"integration.legacy_scroll_" + part:
                        "tests/integration/test_legacy_scroll_" + part + ".lua"
                        for part in ("budgets", "surfaces", "admission", "ownership")}
        catalog = self.runner.load_catalog(root)
        retirement = catalog["retirements"][retired]
        self.assertEqual(retirement, {"replacements": list(replacements), "evidence": evidence})
        self.assertFalse((root / retired).exists())
        self.assertNotIn("fixture.legacy", catalog["components"])
        for component in catalog["components"].values():
            self.assertNotIn(retired, component["paths"])
            self.assertNotIn("fixture.legacy", component["dependencies"])
        for risk in catalog["extended_risks"].values():
            self.assertNotIn("fixture.legacy", risk["triggers"])
            self.assertNotIn("fixture.legacy", risk["suites"])
        display = catalog["extended_risks"]["display_ownership"]
        for owner in replacements:
            self.assertEqual(display["triggers"].count(owner), 1)
            self.assertEqual(display["suites"].count(owner), 1)
        changed = (retired + "\0").encode()
        direct = replacements["integration.legacy_scroll_budgets"]
        scenarios = (
            ("hint", (b"", b"", b""), (retired,), [retired]),
            ("staged-deletion", (changed, b"", b""), (), [retired]),
            ("unstaged-deletion", (b"", changed, b""), (), [retired]),
            ("staged-and-unstaged", (changed, changed, b""), (), [retired]),
            ("overlapping-hints", (changed, changed, b""), (retired, retired), [retired]),
            ("deleted-and-direct-host", (changed, b"", (direct + "\0").encode()), (),
             sorted([retired, direct])),
        )
        original = self.runner.input_stream
        def safe(path):
            self.assertNotEqual(path.relative_to(root).as_posix(), retired,
                                "retired source must never be opened")
            return original(path)
        with mock.patch.object(self.runner, "input_stream", side_effect=safe):
            for name, inventory, hints, changes in scenarios:
                with self.subTest(inventory=name):
                    system = mock.Mock()
                    system.git.side_effect = inventory  # Synthetic inventories; no Git mutation.
                    selected = self.runner.plan(root, "affected", hints, _system=system)
                    self.assertEqual(selected["execution_status"], "READY", selected)
                    self.assertEqual(selected["changes"], changes)
                    self.assertEqual(len(system.git.call_args_list), 3)
                    self.assertIn({"path": retired, **retirement}, selected["retirements"])
                    hosts = {c["component"]: c for c in selected["commands"] if c["kind"] == "host"}
                    self.assertEqual(set(hosts), set(replacements) | {"extended.startup"})
                    self.assertFalse(any(c["kind"] == "legacy_integration" for c in selected["commands"]))
                    self.assertFalse(any(c["blocked_reason"] for c in selected["commands"]))
                    for owner, path in replacements.items():
                        host = hosts[owner]
                        self.assertEqual(host["layer"], "integration")
                        self.assertEqual(host["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
                        self.assertTrue(any(retired + " -> retirement:" + evidence in reason
                                            and "dependent:" + owner in reason for reason in host["reasons"]))
                    extended = hosts["extended.startup"]
                    self.assertEqual(extended["layer"], "extended")
                    self.assertTrue(any("mandatory-extended:extended.startup" in reason
                                        and "display_ownership" in reason for reason in extended["reasons"]))
                    self.assertFalse(any(c["path"] == retired for c in selected["commands"]))
                    self.assertNotIn(retired, selected["lua_paths"])
                    manifest = tuple((c["id"], tuple(c["requested_argv"])) for c in selected["commands"])
                    approval = selected["extended_approval"]
                    self.assertTrue(approval["required"])
                    self.assertEqual(approval, self.runner.extended_approval(
                        root, "affected", selected["catalog_sha256"], manifest))
                    self.assertEqual(approval["scope"]["commands"], [
                        {"id": c["id"], "requested_argv": c["requested_argv"]} for c in selected["commands"]])
                    just_e = ((extended["id"], tuple(extended["requested_argv"])),)
                    self.assertNotEqual(approval["token"], self.runner.extended_approval(
                        root, "affected", selected["catalog_sha256"], just_e)["token"])
            system = mock.Mock(); system.git.return_value = b""
            for profile in ("full", "integration", "unit"):
                with self.subTest(profile=profile):
                    selected = self.runner.plan(root, profile, [retired], _system=system)
                    self.assertEqual(selected["execution_status"], "READY", selected)
                    hosts = {c["component"] for c in selected["commands"] if c["kind"] == "host"}
                    self.assertEqual(set(replacements) & hosts, set() if profile == "unit" else set(replacements))
                    self.assertFalse(any(c["path"] == retired or c.get("layer") == "extended"
                                         for c in selected["commands"]))
                    self.assertFalse(selected["extended_approval"]["required"])
                    if profile == "full":
                        paths = set(replacements.values()) | {
                            "tests/fixtures/legacy_scroll.lua", "tests/fixtures/legacy_scroll_observer.lua"}
                        self.assertTrue({"parse:" + path for path in paths}
                                        <= {c["id"] for c in selected["commands"]})
                        self.assertIn("parse:tests/extended/test_startup_recovery.lua",
                                      {c["id"] for c in selected["commands"]})
            system.git.assert_not_called()

    def test_legacy_scroll_surfaces_real_dependencies_profiles_fanout_and_retired_original(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        owner = "integration.legacy_scroll_surfaces"
        path = "tests/integration/test_legacy_scroll_surfaces.lua"
        self.assertEqual(catalog["components"][owner], {
            "paths": [path], "kind": "fixture",
            "dependencies": ["validation.host", "support.legacy_scroll", "support.legacy_scroll_observer"]})
        self.assertIn(owner, catalog["extended_risks"]["display_ownership"]["triggers"])
        self.assertIn(owner, catalog["extended_risks"]["display_ownership"]["suites"])
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("unit", "integration", "full", "extended"):
            plan = self.runner.plan(root, profile, _system=system)
            self.assertEqual(plan["execution_status"], "READY", plan)
            hosts = {c.get("component"): c for c in plan["commands"] if c["kind"] == "host"}
            self.assertEqual(owner in hosts, profile != "unit")
            self.assertEqual(plan["extended_approval"]["required"], profile == "extended")
            if owner in hosts:
                self.assertEqual(hosts[owner]["layer"], "integration")
                self.assertEqual(hosts[owner]["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
            if profile == "full":
                self.assertIn("parse:" + path, {c["id"] for c in plan["commands"]})
                self.assertFalse(any(c.get("component") == "fixture.legacy" for c in plan["commands"]))
        system.git.assert_not_called()
        for hint, component in (
                (path, owner), ("tests/fixtures/legacy_scroll.lua", "support.legacy_scroll"),
                ("tests/fixtures/legacy_scroll_observer.lua", "support.legacy_scroll_observer"),
                ("tests/fixtures/viewport_runtime.lua", "support.viewport_runtime"),
                ("tests/fixtures/viewport_widgets.lua", "support.viewport_widgets"),
                ("tests/fixtures/viewport_accounts.lua", "support.viewport_accounts"),
                ("tests/fixtures/viewport_surface.lua", "support.viewport_surface"),
                ("CraftArmy/Dashboard.lua", "ca.dashboard")):
            with self.subTest(hint=hint):
                plan = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(plan["execution_status"], "READY", plan)
                hosts = {c.get("component"): c for c in plan["commands"] if c["kind"] == "host"}
                self.assertIn(hint + " -> " + component + " -> dependent:" + owner, hosts[owner]["reasons"])
                self.assertTrue(plan["extended_approval"]["required"])
                if hint == path:
                    self.assertEqual(set(hosts), {owner, "extended.startup"})
        for hint in ("tests/fixtures/legacy_viewport.lua",
                     "CraftArmy/Commands.lua", "CraftArmy/SelfTests.lua"):
            plan = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertNotIn(owner, {c.get("component") for c in plan["commands"]})
        self.assertIn(owner, catalog["retirements"]["tests/legacy_ready_scroll.lua"]["replacements"])

    def test_legacy_scroll_admission_real_owner_dependencies_risk_and_normal_selection(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        owner = "integration.legacy_scroll_admission"
        path = "tests/integration/test_legacy_scroll_admission.lua"
        self.assertEqual(catalog["components"][owner], {
            "paths": [path], "kind": "fixture",
            "dependencies": ["validation.host", "support.legacy_scroll", "support.legacy_scroll_observer"]})
        risk = catalog["extended_risks"]["display_ownership"]
        self.assertIn(owner, risk["triggers"])
        self.assertIn(owner, risk["suites"])
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("unit", "integration", "full", "extended"):
            with self.subTest(profile=profile):
                plan = self.runner.plan(root, profile, _system=system)
                self.assertEqual(plan["execution_status"], "READY", plan)
                hosts = {c.get("component"): c for c in plan["commands"] if c["kind"] == "host"}
                self.assertEqual(owner in hosts, profile != "unit")
                self.assertEqual(plan["extended_approval"]["required"], profile == "extended")
                if owner in hosts:
                    self.assertEqual(hosts[owner]["layer"], "integration")
                    self.assertEqual(hosts[owner]["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
                if profile == "full":
                    self.assertIn("parse:" + path, {c["id"] for c in plan["commands"]})
                    self.assertFalse(any(c.get("component") == "fixture.legacy" for c in plan["commands"]))
        system.git.assert_not_called()
        for hint, component in (
                (path, owner), ("tests/fixtures/legacy_scroll.lua", "support.legacy_scroll"),
                ("tests/fixtures/legacy_scroll_observer.lua", "support.legacy_scroll_observer"),
                ("tests/fixtures/viewport_runtime.lua", "support.viewport_runtime"),
                ("tests/fixtures/viewport_widgets.lua", "support.viewport_widgets"),
                ("tests/fixtures/viewport_accounts.lua", "support.viewport_accounts"),
                ("tests/fixtures/viewport_surface.lua", "support.viewport_surface"),
                ("CraftArmy/Dashboard.lua", "ca.dashboard")):
            with self.subTest(hint=hint):
                plan = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(plan["execution_status"], "READY", plan)
                hosts = {c.get("component"): c for c in plan["commands"] if c["kind"] == "host"}
                self.assertIn(hint + " -> " + component + " -> dependent:" + owner, hosts[owner]["reasons"])
                self.assertTrue(plan["extended_approval"]["required"])
                self.assertIn("extended.startup", hosts)
                if hint == path:
                    self.assertEqual(set(hosts), {owner, "extended.startup"})
        for hint in ("tests/fixtures/legacy_viewport.lua",
                     "CraftArmy/Commands.lua", "CraftArmy/SelfTests.lua"):
            plan = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertNotIn(owner, {c.get("component") for c in plan["commands"]})
        self.assertIn(owner, catalog["retirements"]["tests/legacy_ready_scroll.lua"]["replacements"])
        self.assertNotIn("tests/fixtures/legacy_viewport.lua", catalog["retirements"])

    def test_legacy_scroll_ownership_real_owner_dependencies_risk_and_fanout(self):
        root = SCRIPT.parent.parent
        catalog = self.runner.load_catalog(root)
        owner = "integration.legacy_scroll_ownership"
        path = "tests/integration/test_legacy_scroll_ownership.lua"
        self.assertEqual(catalog["components"][owner], {
            "paths": [path], "kind": "fixture",
            "dependencies": ["validation.host", "support.legacy_scroll", "support.legacy_scroll_observer"]})
        risk = catalog["extended_risks"]["display_ownership"]
        self.assertIn(owner, risk["triggers"])
        self.assertIn(owner, risk["suites"])
        system = mock.Mock(); system.git.return_value = b""
        for profile in ("unit", "integration", "full", "extended"):
            with self.subTest(profile=profile):
                plan = self.runner.plan(root, profile, _system=system)
                self.assertEqual(plan["execution_status"], "READY", plan)
                hosts = {c.get("component"): c for c in plan["commands"] if c["kind"] == "host"}
                self.assertEqual(owner in hosts, profile != "unit")
                self.assertEqual(plan["extended_approval"]["required"], profile == "extended")
                if owner in hosts:
                    self.assertEqual(hosts[owner]["layer"], "integration")
                    self.assertEqual(hosts[owner]["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
                if profile == "full":
                    self.assertIn("parse:" + path, {c["id"] for c in plan["commands"]})
                    self.assertFalse(any(c.get("component") == "fixture.legacy" for c in plan["commands"]))
        system.git.assert_not_called()
        for hint, component in (
                (path, owner), ("tests/fixtures/legacy_scroll.lua", "support.legacy_scroll"),
                ("tests/fixtures/legacy_scroll_observer.lua", "support.legacy_scroll_observer"),
                ("tests/fixtures/viewport_runtime.lua", "support.viewport_runtime"),
                ("tests/fixtures/viewport_widgets.lua", "support.viewport_widgets"),
                ("tests/fixtures/viewport_accounts.lua", "support.viewport_accounts"),
                ("tests/fixtures/viewport_surface.lua", "support.viewport_surface"),
                ("CraftArmy/Dashboard.lua", "ca.dashboard")):
            with self.subTest(hint=hint):
                plan = self.runner.plan(root, "affected", [hint], _system=system)
                self.assertEqual(plan["execution_status"], "READY", plan)
                hosts = {c.get("component"): c for c in plan["commands"] if c["kind"] == "host"}
                self.assertIn(hint + " -> " + component + " -> dependent:" + owner, hosts[owner]["reasons"])
                self.assertTrue(plan["extended_approval"]["required"])
                self.assertIn("extended.startup", hosts)
                if hint == path:
                    self.assertEqual(set(hosts), {owner, "extended.startup"})
                elif component.startswith("support.legacy_scroll"):
                    self.assertEqual(set(hosts), {"integration.legacy_scroll_" + part
                                                 for part in ("budgets", "surfaces", "admission", "ownership")}
                                                | {"extended.startup"})
        for hint in ("tests/fixtures/legacy_viewport.lua",
                     "CraftArmy/Commands.lua", "CraftArmy/SelfTests.lua"):
            plan = self.runner.plan(root, "affected", [hint], _system=system)
            self.assertNotIn(owner, {c.get("component") for c in plan["commands"]})
        self.assertIn(owner, catalog["retirements"]["tests/legacy_ready_scroll.lua"]["replacements"])
        self.assertNotIn("tests/fixtures/legacy_viewport.lua", catalog["retirements"])

    def test_legacy_scroll_exception_is_isolated_to_the_explicit_host_consumers(self):
        root = SCRIPT.parent.parent
        allowed = {"tests/integration/test_legacy_scroll_" + part + ".lua"
                   for part in ("budgets", "surfaces", "admission", "ownership")}
        observer_path = "tests/fixtures/legacy_scroll_observer.lua"
        consumers = set()
        for path in (root / "tests").rglob("*.lua"):
            source = path.read_text()
            if observer_path in source:
                consumers.add(path.relative_to(root).as_posix())
        self.assertEqual(consumers, {"tests/integration/test_legacy_scroll_admission.lua",
                                     "tests/integration/test_legacy_scroll_budgets.lua",
                                     "tests/integration/test_legacy_scroll_ownership.lua",
                                    "tests/integration/test_legacy_scroll_surfaces.lua"})
        self.assertTrue(consumers <= allowed)
        public = (root / "tests/fixtures/legacy_scroll.lua").read_text()
        observer = (root / observer_path).read_text()
        host = (root / "tests/integration/test_legacy_scroll_budgets.lua").read_text()
        surfaces = (root / "tests/integration/test_legacy_scroll_surfaces.lua").read_text()
        admission = (root / "tests/integration/test_legacy_scroll_admission.lua").read_text()
        ownership = (root / "tests/integration/test_legacy_scroll_ownership.lua").read_text()
        for source in (public, observer, host, surfaces, admission, ownership):
            for forbidden in ("debug.setupvalue", "string.dump", "debug.getregistry",
                              "debug.getfenv", "debug.setlocal", "debug.upvaluejoin"):
                self.assertNotIn(forbidden, source)
        for source in (public, host, surfaces, admission, ownership):
            for private in ("debug.getupvalue", "debug.getlocal", "debug.getinfo"):
                self.assertNotIn(private, source)
        self.assertNotIn("debug.sethook", public)
        for source in (public, observer):
            self.assertNotIn("tests/legacy_ready_scroll.lua", source)
            self.assertNotIn("tests/fixtures/legacy_viewport.lua", source)
            self.assertNotIn("CraftArmy/SelfTests.lua", source)
            self.assertNotIn("CraftArmy/Commands.lua", source)
        self.assertEqual(observer.count("debug.getupvalue("), 1)
        self.assertEqual(observer.count("debug.getlocal("), 1)

    def test_startup_extended_actual_approval_binds_entire_selected_manifest_not_only_e_host(self):
        root = SCRIPT.parent.parent
        system = mock.Mock(); system.git.return_value = b""
        selected = self.runner.plan(root, "affected", ["CraftArmy/Dashboard.lua"], _system=system)
        approval = selected["extended_approval"]
        manifest = tuple((e["id"], tuple(e["requested_argv"])) for e in selected["commands"])
        expected = self.runner.extended_approval(root, "affected", selected["catalog_sha256"], manifest)
        self.assertEqual(approval, expected)
        self.assertEqual(len(approval["scope"]["commands"]), len(selected["commands"]))
        just_e = tuple((e["id"], tuple(e["requested_argv"])) for e in selected["commands"]
                       if e.get("component") == "extended.startup")
        reduced = self.runner.extended_approval(root, "affected", selected["catalog_sha256"], just_e)
        self.assertTrue(reduced["required"])
        self.assertNotEqual(approval["token"], reduced["token"])
        self.assertGreater(len(manifest), len(just_e))  # Displayed tokens are NOT execution approval.


class ExtendedExecutionTests(unittest.TestCase):
    """SIMULATED approvals for isolated authored fixtures, never a real project E batch.

    Actual runner/CLI, dispatcher, Lua processes, snapshots/logs and fail-fast; only Git
    metadata is authored (no real repository/index mutation or execution approval).
    """
    cleanup_children = FixtureTests.cleanup_children
    report = FixtureTests.report

    def setUp(self):
        FixtureTests.setUp(self)
        self.assertNotEqual(self.root, SCRIPT.parent.parent)
        for name in ("source.txt", "untracked.txt", "fixture-index"):
            (self.root / name).unlink()
        (self.root / ".git").mkdir()
        (self.root / ".git/index").write_bytes(b"synthetic index, not a Git repository")
        original_git = self.system.git
        def git(root, *args):
            if args == ("rev-parse", "--git-path", "index"):
                return b".git/index\n"
            if args[0] == "diff" or args == ("ls-files", "--others", "--exclude-standard", "-z"):
                return b""
            return original_git(root, *args)
        self.system.git = git
        self.catalog = {"schema_version": 2, "retirements": {}, "components": {
            "code": {"paths": ["CraftArmy/A.lua"], "dependencies": [], "kind": "code"},
            "validation.runner": {"paths": ["tools/run_validation.py", "tests/validation_catalog.json"],
                                  "dependencies": [], "kind": "runner"},
            "validation.host": {"paths": ["tests/run_profile.lua"], "dependencies": ["vendor"], "kind": "host"},
            "vendor": {"paths": ["tests/vendor/luaunit/luaunit.lua"], "dependencies": [], "kind": "vendor"},
            "support": {"paths": ["tests/fixtures/helper.lua"], "dependencies": [], "kind": "support"},
            "normal": {"paths": ["tests/unit/test_normal.lua"], "dependencies": ["validation.host"], "kind": "fixture"},
            "extended.a": {"paths": ["tests/extended/test_a.lua"], "dependencies": ["validation.host", "support"], "kind": "fixture"},
            "extended.b": {"paths": ["tests/extended/test_b.lua"], "dependencies": ["validation.host", "support"], "kind": "fixture"},
        }, "extended_risks": {"safety": {"triggers": ["code"],
            "suites": ["normal", "extended.a", "extended.b"], "reason": "isolated synthetic policy"}}}
        self.system.names = [p for c in self.catalog["components"].values() for p in c["paths"]]
        for path in self.system.names:
            target = self.root / path
            target.parent.mkdir(parents=True, exist_ok=True)
            if path == "tools/run_validation.py":
                continue
            if path in ("tests/run_profile.lua", "tests/vendor/luaunit/luaunit.lua"):
                target.write_bytes((SCRIPT.parent.parent / path).read_bytes())
            elif path.endswith(".lua"):
                target.write_text("local lu=...; return {testFixture=function() lu.assertTrue(true) end}\n")
        self.save_catalog()

    def save_catalog(self):
        (self.root / self.runner.CATALOG).write_text(json.dumps(self.catalog))

    def selected(self, profile="extended"):
        selected = self.runner.plan(self.root, profile, _system=self.system)
        self.assertEqual(selected["execution_status"], "READY", selected)
        return selected

    def execute(self, selected, token=None, actor="implementer", **kwargs):
        with redirect_stdout(io.StringIO()) as out, redirect_stderr(io.StringIO()) as err:
            code = self.runner.execute(self.root, actor, _plan=selected, _system=self.system,
                                       approve_extended=token, **kwargs)
        self.output, self.errors = out.getvalue(), err.getvalue()
        return code

    def assert_no_execution(self):
        self.assertEqual(self.system.children, [])
        self.assertEqual(self.system.snapshot_count, 0)
        self.assertEqual(self.system.reports, [])
        self.assertFalse((self.root / "artifacts").exists(), "even output directory must not be created")

    def test_all_actors_missing_malformed_wrong_and_unneeded_tokens_block_without_outputs(self):
        selected = self.selected()
        for actor in self.runner.ACTORS:
            for token in (None, "", "yes", "0" * 64, selected["extended_approval"]["token"].upper()):
                with self.subTest(actor=actor, token=token):
                    self.assertEqual(self.execute(selected, token, actor), 2)
                    self.assertIn("NEW affirmative", self.errors)
                    self.assertIn("no child/output", self.errors)
                    self.assert_no_execution()
        self.assertEqual(self.execute(self.selected("unit"), selected["extended_approval"]["token"]), 2)
        self.assert_no_execution()

    def test_correct_simulated_token_runs_complete_exact_fixture_batch_and_declared_metadata(self):
        selected = self.selected()
        token = selected["extended_approval"]["token"]  # SIMULATED fixture permission only.
        with mock.patch.object(self.runner, "__file__", str(self.root / "tools/run_validation.py")), \
                mock.patch.object(self.runner, "System", return_value=self.system), \
                redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()):
            self.assertEqual(self.runner.main(["--profile", "extended", "--execute", "--actor", "implementer",
                                               "--approve-extended", token]), 0)
        report, directory = self.report()
        self.assertEqual(report["status"], "PASS")
        self.assertEqual(report["schema_version"], 2)
        self.assertEqual(report["selection"], selected)
        self.assertEqual(report["selection"]["schema_version"], 4)
        self.assertEqual(report["extended_approval"]["supplied_token"], token)
        self.assertEqual(report["extended_approval"]["scope"], selected["extended_approval"]["scope"])
        self.assertIn("not authenticated", report["extended_approval"]["attribution"])
        self.assertTrue(report["input_stable"])
        self.assertEqual(len(self.system.children), 3)
        self.assertEqual([c["requested_argv"] for c in report["commands"]],
                         [c["requested_argv"] for c in selected["commands"]])
        self.assertTrue(all(c["status"] == "PASS" for c in report["commands"]))
        for child in self.system.children:
            self.assertEqual(child.returncode, 0)
        self.assertTrue(all((directory / c["stdout"]).is_file() for c in report["commands"]))

    def test_valid_simulated_approval_propagates_assertion_failure_and_not_run_remainder(self):
        (self.root / "tests/extended/test_a.lua").write_text(
            "local lu=...; return {TestBad={testFail=function() lu.assertEquals(1,2,'intended failure') end,"
            "tearDown=function() print('fixture cleanup ran') end}}\n")
        selected = self.selected()
        self.assertEqual(self.execute(selected, selected["extended_approval"]["token"]), 1)
        report, directory = self.report()
        self.assertEqual(report["status"], "FAIL")
        self.assertEqual([c["status"] for c in report["commands"]], ["FAIL", "NOT_RUN", "NOT_RUN"])
        self.assertIn("fixture cleanup ran", (directory / report["commands"][0]["stdout"]).read_text())
        self.assertTrue(all(c["stdout"] is None for c in report["commands"][1:]))
        self.assertEqual(len(self.system.children), 1)
        self.assertEqual(self.system.children[0].returncode, 1)

    def test_matching_old_token_is_rejected_before_output_when_actual_catalog_is_stale(self):
        selected = self.selected()
        self.catalog["extended_risks"]["safety"]["reason"] += " changed semantic catalog"
        self.save_catalog()
        self.assertEqual(self.execute(selected, selected["extended_approval"]["token"]), 2)
        self.assertIn("stale", self.errors)
        self.assert_no_execution()
        fresh = self.selected()
        self.assertNotEqual(fresh["extended_approval"]["token"], selected["extended_approval"]["token"])
        self.assertEqual(self.execute(fresh, selected["extended_approval"]["token"]), 2)
        self.assert_no_execution()

    def test_token_binds_profile_catalog_and_entire_id_argv_manifest_not_extended_subset(self):
        original = self.selected()
        token = original["extended_approval"]["token"]
        changes = (
            lambda p: p.update(profile="affected"),
            lambda p: p.update(catalog_sha256="0" * 64),
            lambda p: p["commands"][-1].update(id="normal-changed"),
            lambda p: p["commands"][-1]["requested_argv"].append("changed-normal-argument"),
            lambda p: p["commands"].pop(),
        )
        for change in changes:
            selected = copy.deepcopy(original)
            change(selected)
            manifest = tuple((e["id"], tuple(e["requested_argv"])) for e in selected["commands"])
            selected["extended_approval"] = self.runner.extended_approval(
                self.root, selected["profile"], selected["catalog_sha256"], manifest)
            self.assertNotEqual(token, selected["extended_approval"]["token"])
            self.assertEqual(self.execute(selected, token), 2)
            self.assert_no_execution()

    def test_private_manifests_aliases_and_lied_about_layers_cannot_bypass_gate(self):
        path = "tests/extended/test_a.lua"
        token = self.selected()["extended_approval"]["token"]
        for alias in (path, "./" + path, "tests/unit/../extended/test_a.lua", str(self.root / path)):
            manifest = (("not-labelled-extended", ("lua5.1", "./tests/run_profile.lua", alias)),)
            for actor in self.runner.ACTORS:
                with redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()):
                    self.assertEqual(self.runner.execute(self.root, actor, _manifest=manifest,
                                                        _system=self.system), 2)
                    self.assertEqual(self.runner.execute(self.root, actor, _manifest=manifest,
                                                        _system=self.system, approve_extended=token), 2)
                self.assert_no_execution()
        selected = self.selected("unit")
        selected["commands"][0]["requested_argv"] = ["lua5.1", "tests/run_profile.lua", path]
        selected["commands"][0]["layer"] = "unit"
        self.assertEqual(self.execute(selected), 2)
        self.assert_no_execution()
        # Intrinsic historical guard still precedes the extended declaration guard.
        selected["commands"][0]["requested_argv"].append("./tools/check_dashboard.py")
        self.assertEqual(self.execute(selected, token), 2)
        self.assertIn("historical", self.errors)
        self.assert_no_execution()

    def test_actual_cli_gates_isolated_fixture_not_real_project_and_rejects_invalid_usage(self):
        with mock.patch.object(self.runner, "__file__", str(self.root / "tools/run_validation.py")), \
                mock.patch.object(self.runner, "System", return_value=self.system):
            for actor in self.runner.ACTORS:
                with redirect_stdout(io.StringIO()) as output, redirect_stderr(io.StringIO()) as error:
                    self.assertEqual(self.runner.main(["--profile", "extended", "--execute", "--actor", actor]), 2)
                displayed = json.loads(output.getvalue())
                self.assertTrue(displayed["extended_approval"]["required"])
                self.assertIn("UNKNOWN", displayed["extended_approval"]["estimate"])
                self.assertIn("NEW affirmative", error.getvalue())
                self.assert_no_execution()
            for args in (["--approve-extended", "yes"], ["--profile", "extended", "--approve-extended", "yes"],
                         ["--execute", "--actor", "primary", "--approve-extended", "yes"],
                         ["--profile", "extended", "--execute", "--actor", "primary", "--approve-ext", "yes"]):
                with redirect_stderr(io.StringIO()), self.assertRaises(SystemExit) as caught:
                    self.runner.main(args)
                self.assertEqual(caught.exception.code, 2)
                self.assert_no_execution()

    def test_extended_profile_still_requires_approval_when_every_fixture_overlaps_normal(self):
        for owner in ("extended.a", "extended.b"):
            for path in self.catalog["components"].pop(owner)["paths"]:
                (self.root / path).unlink()
                self.system.names.remove(path)
        self.catalog["extended_risks"]["safety"]["suites"] = ["normal"]
        self.save_catalog()
        selected = self.selected()
        self.assertEqual(selected["extended_only_discovered"], 0)
        self.assertTrue(selected["extended_approval"]["required"])
        self.assertEqual(self.execute(selected), 2)
        self.assert_no_execution()
        self.assertEqual(self.execute(selected, selected["extended_approval"]["token"]), 0)
        self.assertIn("NEW affirmative", self.errors)
        self.assertEqual(len(self.system.children), 1)
        self.assertEqual(self.report()[0]["commands"][0]["status"], "PASS")

    def test_approved_fixture_retains_prechild_snapshot_resampling_and_no_drift_pass(self):
        selected = self.selected()
        def drift(n):
            if n == 2:
                self.system.head = b"synthetic changed head\n"
        self.system.on_snapshot = drift
        self.assertEqual(self.execute(selected, selected["extended_approval"]["token"]), 2)
        report, _ = self.report()
        self.assertEqual(report["status"], "BLOCKED")
        self.assertIn("selection/input changed", report["reasons"][0])
        self.assertEqual(self.system.children, [])
        self.assertTrue(all(c["status"] == "NOT_RUN" for c in report["commands"]))


class LuaHostTests(unittest.TestCase):
    def setUp(self):
        self.lua = shutil.which("lua5.1")
        self.assertIsNotNone(self.lua, "Lua5.1 unavailable: controlled framework compatibility NOT RUN, not PASS")
        self.temp = tempfile.TemporaryDirectory(prefix="tr01-luahost-", dir=temp_base())
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        for path in ("tests/run_profile.lua", "tests/vendor/luaunit/luaunit.lua"):
            target = self.root / path
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes((SCRIPT.parent.parent / path).read_bytes())
        (self.root / "tests/unit").mkdir()
        (self.root / "tests/integration").mkdir()
        (self.root / "tests/extended").mkdir()

    def run_host(self, files, paths, expected):
        for path, text in files.items():
            (self.root / path).write_text(text)
        # No real project suite, addon, network or output directory. Environment JUnit must not write.
        env = dict(os.environ, LUAUNIT_OUTPUT="junit", LUAUNIT_JUNIT_FNAME="must-not-exist")
        result = subprocess.run([self.lua, "tests/run_profile.lua", *paths], cwd=self.root, env=env,
                                capture_output=True, timeout=15)
        self.assertEqual(result.returncode, expected, result.stdout + result.stderr)
        self.assertFalse((self.root / "must-not-exist.xml").exists())
        return result

    def test_framework51_runs_exact_returned_functions_and_classes_with_teardown(self):
        source = """local lu=...; local cleaned=false
return {TestScope={setUp=function(self) self.value=3 end,
 testGood=function(self) lu.assertEquals(self.value,3) end,
 tearDown=function(self) self.value=nil; cleaned=true end},
 testLast=function() lu.assertTrue(cleaned); lu.assertEquals(lu.VERSION,'3.5') end}
"""
        result = self.run_host({"tests/unit/test_one.lua": source}, ["tests/unit/test_one.lua"], 0)
        self.assertIn(b"Ran 2 tests", result.stdout)

    def test_selected_files_isolation_and_deterministic_order(self):
        result = self.run_host({
            "tests/unit/test_a.lua": "local lu=...; isolated=3; return {testA=function() lu.assertEquals(isolated,3) end}",
            "tests/integration/test_b.lua": "local lu=...; return {testB=function() lu.assertNil(isolated) end}",
            "tests/unit/test_unselected.lua": "error('unselected input executed')"},
            ["tests/unit/test_a.lua", "tests/integration/test_b.lua"], 0)
        self.assertIn(b"Ran 2 tests", result.stdout)

    def test_negative_assertion_error_and_setup_fault_cannot_pass(self):
        for body in ("return {testBad=function() lu.assertEquals(1,2) end}",
                     "return {testBad=function() error('expected fault') end}",
                     "return {TestBad={setUp=function() error('setup fault') end,testBad=function() end}}",
                     "return {TestBad={tearDown=function() error('teardown fault') end,testBad=function() end}}"):
            with self.subTest(body=body):
                self.run_host({"tests/unit/test_bad.lua": "local lu=...; " + body}, ["tests/unit/test_bad.lua"], 1)

    def test_empty_invalid_duplicate_unsafe_missing_and_load_failure_fail_closed(self):
        self.run_host({}, [], 2)
        for paths in (["../x"], ["tests/dashboard.lua"], ["tests/unit/test_one.lua"] * 2,
                      ["tests/unit/test_missing.lua"]):
            self.run_host({}, paths, 2)
        for content in ("return {}", "return {TestEmpty={}}", "return {testBad=42}",
                        "return {TestBad={testBad=42}}", "error('load fault')", "return {['test.a']=function() end}"):
            with self.subTest(content=content):
                self.run_host({"tests/unit/test_bad.lua": content}, ["tests/unit/test_bad.lua"], 2)

    def test_early_exit_zero_is_detected_not_success(self):
        self.run_host({"tests/unit/test_exit.lua": "return {testExit=function() os.exit(0) end}"},
                      ["tests/unit/test_exit.lua"], 1)
        self.run_host({"tests/unit/test_exit.lua": "os.exit(0)"}, ["tests/unit/test_exit.lua"], 2)

    def test_n07_missing_empty_and_failing_exact_host_are_not_pass(self):
        path = "tests/integration/test_native_tool_letters.lua"
        self.run_host({}, [path], 2)
        for source, code in (("return {}", 2), ("return {TestNativeToolLetters={}}", 2),
                             ("local lu=...; return {testLetter=function() lu.assertEquals('', 'R') end}", 1)):
            with self.subTest(source=source):
                self.run_host({path: source}, [path], code)

    def test_remaining_native_exact_hosts_missing_empty_or_assertion_failure_never_pass(self):
        for suffix in ("movement", "scheduling", "qualification", "surfaces", "lifecycle", "containment", "collection"):
            path = "tests/integration/test_native_" + suffix + ".lua"
            with self.subTest(path=path):
                self.run_host({}, [path], 2)
                for source, code in (("return {}", 2), ("return {TestNative={}}", 2),
                                     ("local lu=...; return {testBroken=function() lu.assertTrue(false) end}", 1)):
                    self.run_host({path: source}, [path], code)

    def test_fault_harness_restores_and_rejects_runtime_or_wrong_assertion(self):
        support = self.root / "tests/fixtures/cooking_enchant.lua"
        support.parent.mkdir()
        support.write_bytes((SCRIPT.parent.parent / "tests/fixtures/cooking_enchant.lua").read_bytes())
        body = '''local lu=...; local F=assert(loadfile('tests/fixtures/cooking_enchant.lua'))()
return {testHarness=function()
 local object={read=function() return 1 end}; local original=object.read
 local assertion=function() lu.assertEquals(object.read(),1,'target predicate') end
 F.Kill(lu,'controlled kill',object,'read',function() return 2 end,assertion,'target predicate')
 local cleaned=false
 F.Kill(lu,'cleanup kill',object,'read',function() return 2 end,assertion,'target predicate',function()
  cleaned=true; lu.assertIs(object.read,original)
 end)
 lu.assertTrue(cleaned)
 F.Kill(lu,'literal marker',object,'read',function() return 2 end,function()
  lu.assertEquals(object.read(),1,'target-predicate / literal [value]')
 end,'target-predicate / literal [value]')
 for _,probe in ipairs({
  {function() error('setup/runtime') end,'target predicate'},
  {function() return 2 end,'wrong predicate'},
  {function() return 1 end,'target predicate'}}) do
  local ok,why=pcall(F.Kill,lu,'rejected kill',object,'read',probe[1],assertion,probe[2])
  lu.assertFalse(ok); lu.assertStrContains(why,lu.FAILURE_PREFIX)
  lu.assertIs(object.read,original); assertion()
 end
end}
'''
        self.run_host({"tests/unit/test_harness.lua": body}, ["tests/unit/test_harness.lua"], 0)

    def test_retired_replacement_failure_or_empty_suite_never_becomes_pass(self):
        runner = load_runner()
        components = {
            "validation.host": {"paths": ["tests/run_profile.lua"], "dependencies": [], "kind": "host"},
            "vendor": {"paths": ["tests/vendor/luaunit/luaunit.lua"], "dependencies": [], "kind": "vendor"},
            "replacement": {"paths": ["tests/unit/test_replacement.lua"], "dependencies": ["validation.host"], "kind": "fixture"},
        }
        (self.root / "docs").mkdir()
        (self.root / "docs/map.md").write_text('<a id="coverage"></a>\n')
        catalog = {"schema_version": 2, "components": components, "extended_risks": {}, "retirements": {
            "tests/old.lua": {"replacements": ["replacement"], "evidence": "docs/map.md#coverage"}}}
        # Controlled LuaUnit hosts only. Metadata READY is not execution success/approval.
        for source, code in (("local lu=...; return {testBad=function() lu.assertEquals(1,2) end}", 1),
                             ("return {}", 2)):
            path = "tests/unit/test_replacement.lua"
            (self.root / path).write_text(source)
            system = mock.Mock()
            system.git.return_value = b""
            selected = runner.plan(self.root, "affected", ["tests/old.lua"], _catalog=catalog, _system=system)
            self.assertEqual(selected["execution_status"], "READY", selected)
            replacement = next(c for c in selected["commands"] if c["kind"] == "host")
            self.assertEqual(replacement["requested_argv"], ["lua5.1", "tests/run_profile.lua", path])
            self.run_host({path: source}, [path], code)
            self.assertFalse((self.root / "tests/old.lua").exists())

    def test_scroll_retirement_each_controlled_replacement_empty_or_failure_is_not_pass(self):
        runner = load_runner()
        live = runner.load_catalog(SCRIPT.parent.parent)
        retired = "tests/scroll_performance.lua"
        replacements = live["retirements"][retired]["replacements"]
        components = {
            "validation.host": {"paths": ["tests/run_profile.lua"], "dependencies": [], "kind": "host"},
            "vendor": {"paths": ["tests/vendor/luaunit/luaunit.lua"], "dependencies": [], "kind": "vendor"},
        }
        files = {}
        for owner in replacements:
            path = live["components"][owner]["paths"][0]
            components[owner] = {"paths": [path], "dependencies": ["validation.host"], "kind": "fixture"}
            files[path] = "return {testGood=function() end}"
            (self.root / path).write_text(files[path])
        (self.root / "docs").mkdir()
        (self.root / "docs/map.md").write_text('<a id="coverage"></a>\n')
        catalog = {"schema_version": 2, "components": components, "extended_risks": {}, "retirements": {
            retired: {"replacements": replacements, "evidence": "docs/map.md#coverage"}}}
        paths = sorted(files)
        system = mock.Mock(); system.git.return_value = b""
        # Synthetic bodies at the real five mapped names; never run project runtime hosts.
        for owner in replacements:
            path = components[owner]["paths"][0]
            for source, code in (("return {}", 2),
                                 ("local lu=...; return {testBad=function() lu.assertEquals(1,2) end}", 1)):
                with self.subTest(owner=owner, code=code):
                    (self.root / path).write_text(source)
                    selected = runner.plan(self.root, "affected", [retired], _catalog=catalog, _system=system)
                    self.assertEqual(selected["execution_status"], "READY", selected)
                    self.assertEqual({c["component"] for c in selected["commands"] if c["kind"] == "host"},
                                     set(replacements))
                    self.run_host({**files, path: source}, paths, code)
                    (self.root / path).write_text(files[path])
                    self.assertFalse((self.root / retired).exists())

    def test_native_retirement_all_eleven_controlled_replacements_empty_or_failing_never_pass(self):
        runner = load_runner()
        live = runner.load_catalog(SCRIPT.parent.parent)
        retired = "tests/native_viewport.lua"
        self.assertEqual(live["retirements"][retired]["replacements"], NATIVE_REPLACEMENTS)
        components = {
            "validation.host": {"paths": ["tests/run_profile.lua"], "dependencies": [], "kind": "host"},
            "vendor": {"paths": ["tests/vendor/luaunit/luaunit.lua"], "dependencies": [], "kind": "vendor"},
        }
        files = {}
        for owner in NATIVE_REPLACEMENTS:
            path = live["components"][owner]["paths"][0]
            components[owner] = {"paths": [path], "dependencies": ["validation.host"], "kind": "fixture"}
            files[path] = "return {testGood=function() end}"
            (self.root / path).write_text(files[path])
        (self.root / "docs").mkdir()
        (self.root / "docs/map.md").write_text('<a id="coverage"></a>\n')
        catalog = {"schema_version": 2, "components": components, "extended_risks": {}, "retirements": {
            retired: {"replacements": NATIVE_REPLACEMENTS, "evidence": "docs/map.md#coverage"}}}
        system = mock.Mock(); system.git.return_value = b""
        # Only synthetic bodies at mapped names; never execute real project hosts here.
        for owner in NATIVE_REPLACEMENTS:
            path = components[owner]["paths"][0]
            for source, code in (("return {}", 2), ("return {TestNative={}}", 2),
                                 ("local lu=...; return {testBad=function() lu.assertEquals(1,2) end}", 1)):
                with self.subTest(owner=owner, code=code):
                    (self.root / path).write_text(source)
                    selected = runner.plan(self.root, "affected", [retired], _catalog=catalog, _system=system)
                    self.assertEqual(selected["execution_status"], "READY", selected)
                    self.assertEqual({c["component"] for c in selected["commands"] if c["kind"] == "host"},
                                     set(NATIVE_REPLACEMENTS))
                    self.run_host({**files, path: source}, sorted(files), code)
                    (self.root / path).write_text(files[path])
                    self.assertFalse((self.root / retired).exists())

    def test_extended_dispatcher_exact_files_order_scope_isolation_and_cleanup(self):
        extended = """local lu=...; isolated=4; local cleaned=false
return {TestExtended={setUp=function(self) self.value=7 end,
 testGood=function(self) lu.assertEquals(self.value,7); lu.assertEquals(isolated,4); print('extended-first') end,
 tearDown=function(self) self.value=nil; cleaned=true end},
 testAfter=function() lu.assertTrue(cleaned); print('extended-clean') end}
"""
        result = self.run_host({
            "tests/extended/test_a.lua": extended,
            "tests/integration/test_b.lua": "local lu=...; return {testGood=function() lu.assertNil(isolated); print('normal-after') end}",
            "tests/extended/test_unselected.lua": "error('unselected extended input ran')"},
            ["tests/integration/test_b.lua", "tests/extended/test_a.lua"], 0)
        self.assertIn(b"Ran 3 tests", result.stdout)
        self.assertLess(result.stdout.index(b"extended-first"), result.stdout.index(b"extended-clean"))
        self.assertLess(result.stdout.index(b"extended-clean"), result.stdout.index(b"normal-after"))

    def test_extended_dispatcher_fault_empty_setup_teardown_and_exit_never_pass(self):
        cases = (("return {testBad=function() lu.assertEquals(1,2) end}", 1),
                 ("return {testBad=function() error('runtime') end}", 1),
                 ("return {TestBad={setUp=function() error('setup') end,testBad=function() end}}", 1),
                 ("return {TestBad={tearDown=function() error('teardown') end,testBad=function() end}}", 1),
                 ("return {testBad=function() os.exit(0) end}", 1),
                 ("os.exit(0)", 2), ("return {}", 2), ("return {TestEmpty={}}", 2),
                 ("return {testBad=42}", 2), ("error('load fault')", 2))
        for source, code in cases:
            with self.subTest(source=source):
                self.run_host({"tests/extended/test_fault.lua": "local lu=...; " + source},
                              ["tests/extended/test_fault.lua"], code)

    def test_extended_dispatcher_ascii_alias_duplicate_and_missing_guards(self):
        for paths in (["tests/extended/test_é.lua"], ["./tests/extended/test_a.lua"],
                      ["tests/extended/../extended/test_a.lua"], ["tests/extended/test_bad-name.lua"],
                      ["tests/extended/test_missing.lua"], ["tests/extended/test_a.lua"] * 2):
            with self.subTest(paths=paths):
                self.run_host({}, paths, 2)


if __name__ == "__main__":
    unittest.main(verbosity=2)
