#!/usr/bin/env python3
"""Test stand-in for test-infra/.github/scripts/export_matrix_variables.py.

The action expects callers to have checked out pytorch/test-infra into a
"test-infra" directory. This fixture mimics the script: it reads the matrix
JSON and prints KEY=VALUE lines (quoted when --add-quotes-around-value is
passed). It also records its argv so tests can assert on the flags used.
"""
import argparse
import json
import os
import sys


def main() -> None:
    log = os.path.join(os.environ.get("RUNNER_TEMP", "/tmp"), "export_args.log")
    with open(log, "a") as f:
        f.write(" ".join(sys.argv[1:]) + "\n")

    parser = argparse.ArgumentParser()
    parser.add_argument("--input-file", required=True)
    parser.add_argument("--add-quotes-around-value", action="store_true")
    args = parser.parse_args()

    with open(args.input_file) as f:
        matrix = json.load(f)

    for key, value in matrix.items():
        name = key.upper().replace("-", "_")
        if args.add_quotes_around_value:
            print(f'{name}="{value}"')
        else:
            print(f"{name}={value}")


if __name__ == "__main__":
    main()
