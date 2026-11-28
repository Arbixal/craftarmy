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
import subprocess
import sys
import tempfile
import time
import unittest
from unittest import mock

SCRIPT = Path(__file__).resolve().parents[1] / "tools/run_validation.py"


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
        self.assertEqual(len(plan["commands"]), 18)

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
        old = ("display_cache render_transactions native_viewport render_diff scroll_performance "
               "cooking_enchant fontstring_continuity collection_continuity refresh_continuity "
               "profession_completion gathering_activation profession_expansion dashboard run").split()
        expected = [["python3", "-B", "tests/test_validation_runner.py"]]
        expected += [["lua5.1", "tests/" + name + ".lua"] for name in old]
        expected += [["python3", "tools/check_dashboard.py"], ["python3", "tools/check_diagnostics.py"],
                     ["git", "diff", "--no-ext-diff", "--check"]]
        self.assertEqual([c["requested_argv"] for c in runner.commands()], expected)
        self.assertEqual(len(set(c["id"] for c in runner.commands())), 18)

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
            with mock.patch.object(runner, "execute", return_value=19) as execute:
                self.assertEqual(runner.main(["--execute", "--actor", actor]), 19)
                execute.assert_called_once_with(SCRIPT.resolve().parent.parent, actor)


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
        paths = list((self.root / "artifacts/validation-runs").glob("*/results.json"))
        self.assertEqual(len(paths), 1)
        return json.loads(paths[0].read_text()), paths[0].parent

    def test_serial_success_full_streams_argv_identity_atomic_reports(self):
        probes = self.manifest(
            "import pathlib,sys; assert not pathlib.Path('order').exists(); "
            "pathlib.Path('order').write_text('1'); sys.stdout.buffer.write(b'x'*2100123); "
            "sys.stderr.buffer.write(b'y'*1100321)",
            "import pathlib; assert pathlib.Path('order').read_text()=='1'; print('second')")
        self.assertEqual(self.run_fixtures(probes), 0)
        report, directory = self.report()
        self.assertEqual(report["status"], "PASS")
        self.assertEqual(report["schema_version"], 1)
        self.assertIn("DECLARED_ONLY", report["attribution"])
        self.assertEqual(report["actor"], "implementer")
        self.assertEqual(report["manifest"], self.runner.identity(probes))
        self.assertEqual(report["runner"]["sha256"], hashlib.sha256(SCRIPT.read_bytes()).hexdigest())
        self.assertEqual((directory / "probe_0.stdout.log").read_bytes(), b"x" * 2100123)
        self.assertEqual((directory / "probe_0.stderr.log").read_bytes(), b"y" * 1100321)
        self.assertNotIn("xxxxx", self.output)
        self.assertEqual(report["commands"][0]["requested_argv"], list(probes[0][1]))
        for item in report["commands"]:
            self.assertTrue(Path(item["actual_argv"][0]).is_absolute())
            self.assertEqual(item["resolved_executable"], item["actual_argv"][0])
            self.assertEqual(item["cwd"], str(self.root))
            self.assertEqual(item["exit_code"], 0)
            self.assertGreaterEqual(item["duration_seconds"], 0)
            self.assertLessEqual(item["started_at"], item["ended_at"])
        for key in ("input_before", "input_after"):
            ref = report[key]
            self.assertEqual(hashlib.sha256((directory / ref["path"]).read_bytes()).hexdigest(), ref["sha256"])
        self.assertEqual(report["input_before"]["sha256"], report["input_after"]["sha256"])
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
        for target in (1, 3, 4, 5):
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
                self.assertEqual(self.run_fixtures(self.manifest("pass")), 2)
                self.assertEqual(len(calls), target)
                self.assertNotIn('"status": "PASS"', self.output)
                if target <= 3:
                    self.assertEqual(len(self.system.children), previous_children)
                else:
                    self.assertEqual(len(self.system.children), previous_children + 1)

    def test_snapshot_file_write_failures_never_pass(self):
        original = self.runner.save_snapshot
        for target in ("input-before.json", "input-after.json"):
            def fail_write(directory, name, value):
                if name == target:
                    raise OSError("controlled snapshot write failure")
                return original(directory, name, value)
            with self.subTest(target=target), \
                    mock.patch.object(self.runner, "save_snapshot", side_effect=fail_write):
                self.assertEqual(self.run_fixtures(), 2)
                self.assertNotIn('"status": "PASS"', self.output)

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

    def test_unique_runs_and_no_reuse(self):
        self.assertEqual(self.run_fixtures(), 0)
        first, directory = self.report()
        frozen = {p.name: p.read_bytes() for p in directory.iterdir()}
        self.assertEqual(self.run_fixtures(), 0)
        self.assertEqual(len(list(directory.parent.iterdir())), 2)
        self.assertEqual({p.name: p.read_bytes() for p in directory.iterdir()}, frozen)
        self.system.fixed_id = first["run_id"]
        self.assertEqual(self.run_fixtures(), 2)
        self.assertEqual({p.name: p.read_bytes() for p in directory.iterdir()}, frozen)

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
        parent = self.root / "artifacts/validation-runs"
        parent.mkdir(parents=True)
        self.system.fixed_id = "collision"
        (parent / "collision").symlink_to(self.root, target_is_directory=True)
        self.assertEqual(self.run_fixtures(), 2)
        self.system.fixed_id = "../../../escape"
        self.assertEqual(self.run_fixtures(), 2)
        self.assertEqual(self.system.children, [])

    def test_output_second_ancestor_symlink_is_rejected(self):
        (self.root / "artifacts").mkdir()
        (self.root / "artifacts/validation-runs").symlink_to(self.root, target_is_directory=True)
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


if __name__ == "__main__":
    unittest.main(verbosity=2)
