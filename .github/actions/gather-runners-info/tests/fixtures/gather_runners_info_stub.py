#!/usr/bin/env python3
"""Test stand-in for scripts/benchmarks/gather_runners_info.py.

The real script lives two directories above the action path in the upstream
monorepo, which is not present when the action is run standalone under act.
This stub mimics its contract: it uses the pip-installed psutil package and the
DEVICE_NAME / DEVICE_TYPE env vars exported by the earlier action steps, and
writes a JSON 'runners' output to $GITHUB_OUTPUT.
"""
import json
import os
import platform

import psutil  # installed by the action's pip step

info = {
    "name": os.environ.get("RUNNER_NAME", "act"),
    "type": os.environ.get("DEVICE_TYPE", ""),
    "device_name": os.environ.get("DEVICE_NAME", ""),
    "cpu_count": psutil.cpu_count(),
    "mem_total": psutil.virtual_memory().total,
    "platform": platform.platform(),
}

with open(os.environ["GITHUB_OUTPUT"], "a") as f:
    f.write(f"runners={json.dumps([info])}\n")
print(json.dumps([info], indent=2))
