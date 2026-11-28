#!/usr/bin/env python3
"""Fixed, opt-in local validation bookkeeping. Not an approval or acceptance gate."""
import argparse
from datetime import datetime, timezone
import fnmatch
import hashlib
import json
import os
from pathlib import Path
import shutil
import signal
import stat
import subprocess
import sys
import time
import uuid

LUA_TESTS = (
    "display_cache", "render_transactions", "native_viewport", "render_diff",
    "scroll_performance", "cooking_enchant", "fontstring_continuity",
    "collection_continuity", "refresh_continuity", "profession_completion",
    "gathering_activation", "profession_expansion", "dashboard", "run",
)
MANIFEST = (
    ("runner", ("python3", "-B", "tests/test_validation_runner.py")),
    *((name, ("lua5.1", "tests/" + name + ".lua")) for name in LUA_TESTS),
    ("dashboard_structure", ("python3", "tools/check_dashboard.py")),
    ("diagnostics_structure", ("python3", "tools/check_diagnostics.py")),
    ("whitespace", ("git", "diff", "--no-ext-diff", "--check")),
)
ACTORS = ("user", "primary", "implementer", "verifier")
CODES = {"PASS": 0, "FAIL": 1, "BLOCKED": 2, "DRIFT": 3, "INTERRUPTED": 130}
COVERAGE = "Git-visible tracked and untracked paths only; sampled identities, not filesystem locks"


class Blocked(Exception):
    """A safe, public bookkeeping failure description (never raw child output)."""


def utc():
    return datetime.now(timezone.utc).isoformat()


def encoded(value):
    return (json.dumps(value, indent=2, sort_keys=True, ensure_ascii=True) + "\n").encode()


def digest(data):
    return hashlib.sha256(data).hexdigest()


def commands(manifest=MANIFEST):
    return [{"id": name, "requested_argv": list(argv)} for name, argv in manifest]


def identity(manifest):
    return {"sha256": digest(encoded(commands(manifest))), "commands": commands(manifest)}


def checked_path(root, relative):
    """Check lexical containment and every existing component without resolving links."""
    rel = Path(relative)
    if rel.is_absolute() or not rel.parts or any(p in ("..", ".") for p in rel.parts):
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


def hash_file(path):
    h = hashlib.sha256()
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
    with os.fdopen(fd, "rb") as stream:
        if not stat.S_ISREG(os.fstat(stream.fileno()).st_mode):
            raise Blocked("unsupported file kind")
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


def snapshot(root, system):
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
    with temporary.open("xb") as stream:
        stream.write(encoded(value))
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temporary, directory / "results.json")


def save_snapshot(directory, name, value):
    data = encoded(value)
    with (directory / name).open("xb") as stream:
        stream.write(data)
    return {"path": name, "sha256": digest(data)}


def new_directory(root, system):
    run_id = system.run_id()
    relative = "artifacts/validation-runs/" + run_id
    target = checked_path(root, relative)
    system.ignored(root, relative + "/")
    # Only create safe, fixed ancestors; never exist_ok on the run directory itself.
    for parent in (root / "artifacts", root / "artifacts/validation-runs"):
        try:
            parent.mkdir(mode=0o700)
        except FileExistsError:
            if parent.is_symlink() or not parent.is_dir():
                raise Blocked("unsafe output ancestor")
    target.mkdir(mode=0o700)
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


def execute(root, actor, *, _manifest=MANIFEST, _system=None):
    """Private fixture injection is intentionally absent from the public CLI."""
    system = _system or System()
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
        run_id, directory = new_directory(root, system)
        entries = []
        for item in commands(_manifest):
            entries.append(dict(item, actual_argv=None, resolved_executable=None,
                                cwd=str(root), status="NOT_RUN", reason="pending",
                                started_at=None, ended_at=None, duration_seconds=None,
                                exit_code=None, stdout=None, stderr=None))
        report = dict(schema_version=1, run_id=run_id, root=str(root), actor=actor,
                      attribution="DECLARED_ONLY; not authenticated or independent evidence",
                      started_at=utc(), ended_at=None, status="RUNNING", reasons=[],
                      manifest=identity(_manifest), runner={"path": "tools/run_validation.py",
                      "sha256": hash_file(checked_path(root, "tools/run_validation.py"))},
                      coverage=COVERAGE, exclusions="See input snapshots; excluded before content reads",
                      input_before=None, input_after=None, commands=entries)
        persist()
        for item in entries:
            tool = system.which(item["requested_argv"][0])
            if not tool:
                raise Blocked("missing executable: " + item["requested_argv"][0])
            item["resolved_executable"] = str(Path(tool).absolute())
            item["actual_argv"] = [item["resolved_executable"], *item["requested_argv"][1:]]
        before = system.snapshot(root)
        report["input_before"] = save_snapshot(directory, "input-before.json", before)
        persist()
        status = "PASS"
        for entry in entries:
            start = time.monotonic()
            launched = False
            try:
                out_name = entry["id"] + ".stdout.log"
                err_name = entry["id"] + ".stderr.log"
                with system.open_log(directory / out_name) as out:
                    with system.open_log(directory / err_name) as err:
                        entry.update(status="RUNNING", reason=None, started_at=utc(),
                                     stdout=out_name, stderr=err_name)
                        persist()
                        child = system.popen(entry["actual_argv"], cwd=root, shell=False,
                                             env=git_env(), stdout=out, stderr=err,
                                             start_new_session=(os.name == "posix"))
                        launched = True
                        code = child.wait()
                        child = None
                        entry.update(exit_code=code, status="PASS" if code == 0 else "FAIL")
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
            if entry["exit_code"] != 0:
                status = "FAIL"
                reasons.append("child failed: " + entry["id"])
            persist()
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
        report.update(status=status, reasons=reasons, ended_at=utc())
        try:
            if after is not None:
                report["input_after"] = save_snapshot(directory, "input-after.json", after)
            system.write_report(directory, report)
        except (OSError, Blocked, ValueError, KeyboardInterrupt):
            print("BLOCKED: final report/snapshot could not be safely persisted; no PASS claim; " +
                  "; ".join(reasons), file=sys.stderr)
            return 2
        print(json.dumps({"status": status, "report": str(directory / "results.json"),
                          "actor": actor, "attribution": "DECLARED_ONLY"}))
    else:
        print("BLOCKED: safe run report unavailable; no evidence persistence claimed; " +
              "; ".join(reasons), file=sys.stderr)
    return CODES[status]


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    parser.add_argument("--execute", action="store_true", help="requires approval of the entire fixed batch")
    parser.add_argument("--actor", choices=ACTORS, help="declared label, not authenticated identity")
    args = parser.parse_args(argv)
    if args.execute != bool(args.actor):
        parser.error("--execute and --actor must be supplied together")
    if not args.execute:
        print(json.dumps({"schema_version": 1, "status": "PLAN_ONLY", "commands": commands(),
                          "attribution": "actor is declared only; execution requires fresh full-batch approval"}, indent=2))
        return 0
    root = Path(__file__).resolve().parent.parent
    return execute(root, args.actor)


if __name__ == "__main__":
    sys.exit(main())
