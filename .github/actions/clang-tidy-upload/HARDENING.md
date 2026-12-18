<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--clang-tidy-upload/v20261215-213929

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--clang-tidy-upload/v20261215-213929** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Check if binaries have changed' step puts ${{ inputs.platform }} and ${{ inputs.version }} straight into the run: script. Line 28: --s3-key "${{ inputs.platform }}/${{ inputs.version }}/clang-tidy". Line 31: --s3-key "${{ inputs.platform }}/${{ inputs.version }}/clang-format". Fix: pass the values through env: (for example PLATFORM and VERSION) and use them double-quoted, like "$PLATFORM/$VERSION/clang-tidy".

Locations:

- `action.yml:28`
- `action.yml:31`

### unpinned-uses (severity: high)

Some uses: references point to tags instead of full commit SHAs: aws-actions/configure-aws-credentials@v4 (line 36), seemethere/upload-artifact-s3@v5 (lines 45 and 54), actions/upload-artifact@v6 (lines 64 and 72).

Locations:

- `action.yml:36`
- `action.yml:45`
- `action.yml:54`
- `action.yml:64`
- `action.yml:72`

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

I fixed all findings in action.yml.

Injection: the 'Check if binaries have changed' step had inputs.platform and inputs.version written straight into its script. They now come in through the step's env: block as PLATFORM and VERSION, and the script uses them double-quoted ("$PLATFORM/$VERSION/clang-tidy" and "$PLATFORM/$VERSION/clang-format").

Pinning: each uses: now points to a full commit SHA resolved with lookup_action_sha, with the old tag kept as a comment:
- aws-actions/configure-aws-credentials: 7474bc4690e29a8392af63c5b98e7449536d5c3a # v4
- seemethere/upload-artifact-s3 (both steps): baba72d0712b404f646cebe0730933554ebce96a # v5
- actions/upload-artifact (both steps): b7c566a772e6b6bfb58ed0dc250532a479d7789f # v6

The inputs used in with: fields (s3-prefix, artifact names) were left alone, since they are not run by a shell. Nothing was run to test the changes.

