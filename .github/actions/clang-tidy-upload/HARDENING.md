<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--clang-tidy-upload/v20261130-212134

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--clang-tidy-upload/v20261130-212134** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): The 'Check if binaries have changed' step puts GitHub expressions straight into the run: script, e.g. `--s3-key "${{ inputs.platform }}/${{ inputs.version }}/clang-tidy"` and `--s3-key "${{ inputs.platform }}/${{ inputs.version }}/clang-format"`. The double quotes do not help, because the values are substituted into the script text before the shell runs it. Fix: move inputs.platform and inputs.version into env: variables and use them double-quoted ("$PLATFORM", "$VERSION").

Locations:

- `action.yml:28`
- `action.yml:31`

### unpinned-uses (severity: high)

These uses: references point to a tag instead of a full 40-character commit SHA: `aws-actions/configure-aws-credentials@v4` (line 36), `seemethere/upload-artifact-s3@v5` (lines 45 and 54), `actions/upload-artifact@v6` (lines 63 and 71). Pin each one to a full commit SHA.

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

I moved inputs.platform and inputs.version out of the 'Check if binaries have changed' script and into its env: block. The script now reads them as "$PLATFORM" and "$VERSION" inside the same double-quoted strings, so the s3 keys come out as before. I pinned every uses: line to a full commit SHA and kept the tag as a trailing comment: aws-actions/configure-aws-credentials v4 (7474bc4…), seemethere/upload-artifact-s3 v5 (baba72d…) and actions/upload-artifact v6 (b7c566a…). The SHAs came from lookup_action_sha; I haven't run the action or the analysis again. The ${{ }} expressions left in with:/name:/if: fields are not run by a shell, so I didn't change them.

