#!/usr/bin/env python3
"""Stand-in for tools/clang-tidy-checks/check_s3.py, used only when the real
script is not present in the workspace. Records its arguments and verifies the
local file exists."""
import argparse
import os
import sys

parser = argparse.ArgumentParser()
parser.add_argument("--s3-key", required=True)
parser.add_argument("--local-file", required=True)
args = parser.parse_args()

log = os.environ.get("CHECK_S3_LOG", "/tmp/check_s3_calls.log")
with open(log, "a") as f:
    f.write(f"{args.s3_key} {args.local_file}\n")

if not os.path.isfile(args.local_file):
    print(f"local file {args.local_file} not found")
    sys.exit(1)
print(f"checked {args.s3_key} against {args.local_file}")
