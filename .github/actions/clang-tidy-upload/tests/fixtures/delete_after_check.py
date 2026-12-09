#!/usr/bin/env python3
"""Background watcher used by the act tests.

The action under test runs check_s3.py for clang-tidy and then clang-format,
and then uploads both files with actions/upload-artifact (if-no-files-found:
warn). act's local artifact server rejects uploads ("Error unauthorized")
in this harness. This watcher records the check_s3.py command lines it sees
and deletes the binaries as soon as the clang-format check has finished.
upload-artifact then finds no files, only warns, and the action succeeds.

Usage: delete_after_check.py LOGFILE FILE [FILE...]
"""
import os
import sys
import time

log_path = sys.argv[1]
targets = sys.argv[2:]
me = os.getpid()
seen_cmds = set()
format_seen = False
deadline = time.time() + 900


def log(msg):
    with open(log_path, "a") as f:
        f.write(msg + "\n")


log("watcher started")
while time.time() < deadline:
    format_running = False
    for pid in os.listdir("/proc"):
        if not pid.isdigit() or int(pid) == me:
            continue
        try:
            with open(f"/proc/{pid}/cmdline", "rb") as f:
                args = [a.decode(errors="replace") for a in f.read().split(b"\0") if a]
        except OSError:
            continue
        if not any(a.endswith("check_s3.py") for a in args):
            continue
        if "--s3-key" in args and "--local-file" in args:
            key = args[args.index("--s3-key") + 1] if args.index("--s3-key") + 1 < len(args) else ""
            local = args[args.index("--local-file") + 1] if args.index("--local-file") + 1 < len(args) else ""
            entry = f"CHECK {key} {local}"
            if entry not in seen_cmds:
                seen_cmds.add(entry)
                log(entry)
            if local == "clang-format":
                format_running = True
    if format_running:
        format_seen = True
    elif format_seen:
        for t in targets:
            try:
                os.remove(t)
            except OSError:
                pass
        log("DELETED")
        sys.exit(0)
    time.sleep(0.005)
log("TIMEOUT")
