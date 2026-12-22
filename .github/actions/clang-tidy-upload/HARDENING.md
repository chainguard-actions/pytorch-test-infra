<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--clang-tidy-upload/v20261221-213042

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--clang-tidy-upload/v20261221-213042** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the step 'Check if binaries have changed' puts GitHub Actions expressions straight into its run: script: `--s3-key "${{ inputs.platform }}/${{ inputs.version }}/clang-tidy"` and `--s3-key "${{ inputs.platform }}/${{ inputs.version }}/clang-format"`. The inputs are substituted into the script text before the shell runs, so a value containing shell metacharacters (for example a closing quote followed by $(...)) can run commands. Fix: pass the inputs through env: variables and reference them double-quoted.

Locations:

- `action.yml:29`
- `action.yml:32`

### unpinned-uses (severity: high)

These uses: references point to mutable tags instead of 40-character commit SHAs: aws-actions/configure-aws-credentials@v4, seemethere/upload-artifact-s3@v5 (twice), actions/upload-artifact@v6 (twice).

Locations:

- `action.yml:36`
- `action.yml:45`
- `action.yml:54`
- `action.yml:63`
- `action.yml:71`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.platform }}" appears directly in run: block of step "Check if binaries have changed"; move to env: map

Locations:

- `action.yml:29`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.version }}" appears directly in run: block of step "Check if binaries have changed"; move to env: map

Locations:

- `action.yml:29`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.platform }}" appears directly in run: block of step "Check if binaries have changed"; move to env: map

Locations:

- `action.yml:32`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.version }}" appears directly in run: block of step "Check if binaries have changed"; move to env: map

Locations:

- `action.yml:32`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, static-inline-injection, unpinned-uses

**Notes:**

In action.yml, the 'Check if binaries have changed' step now gets inputs.platform and inputs.version through env: variables (INPUT_PLATFORM and INPUT_VERSION). The script uses them double-quoted inside the --s3-key arguments, so the call to check_s3.py works as before. All five uses: references are pinned to the commit SHAs that lookup_action_sha returned, with the original tag in a trailing comment: aws-actions/configure-aws-credentials v4, seemethere/upload-artifact-s3 v5 (twice) and actions/upload-artifact v6 (twice). I left the ${{ }} expressions in the with: inputs alone, because with: values are not run by a shell. Nothing was run to test the changes.

