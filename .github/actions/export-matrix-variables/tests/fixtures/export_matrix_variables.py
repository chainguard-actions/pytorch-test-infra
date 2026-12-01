#!/usr/bin/env python3
"""Test stub mirroring pytorch/test-infra .github/scripts/export_matrix_variables.py.

Reads a JSON matrix from --input-file and prints KEY=VALUE lines (upper-cased keys),
optionally wrapping values in double quotes with --add-quotes-around-value.
"""
import argparse
import json


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--input-file", required=True)
    parser.add_argument("--add-quotes-around-value", action="store_true")
    args = parser.parse_args()
    with open(args.input_file) as f:
        matrix = json.load(f)
    for key, value in matrix.items():
        if isinstance(value, (dict, list)):
            value = json.dumps(value)
        if args.add_quotes_around_value:
            print(f'{key.upper()}="{value}"')
        else:
            print(f"{key.upper()}={value}")


if __name__ == "__main__":
    main()
