#!/usr/bin/env python3
"""Fallback stub of test-infra/.github/scripts/export_matrix_variables.py.

Only used when the real script is not present in the workspace.
"""
import argparse
import json


def main() -> None:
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
