<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--bc-lint/v20261215-021312

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--bc-lint/v20261215-021312** was hardened automatically. 11 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps reference actions by mutable tag instead of a 40-char commit SHA: line 30 'uses: actions/checkout@v4' and line 39 'uses: actions/checkout@v4'. In addition, line 35 checks out pytorch/test-infra at 'ref: main' and then runs its scripts. That is a mutable branch.

Locations:

- `action.yml:30`
- `action.yml:39`

### script-injection (severity: high)

Rule (a): step 'Merge PR changes onto base' puts expressions directly into the run script: git fetch origin "${{ inputs.head_sha }}", git fetch origin "${{ inputs.base_sha }}", git reset --hard "${{ inputs.base_sha }}", git merge "${{ inputs.head_sha }}". Move them to env: variables and reference them as quoted "$VAR".

Locations:

- `action.yml:54`

### script-injection (severity: high)

Rule (a): step 'Build and run BC-linter' puts expressions directly into the run script without quotes: '--base-commit=${{ inputs.base_sha }}', '--head-commit=${{ steps.merge_changes.outputs.new_head_sha }}', '${{ inputs.suppression == 'true' && '--suppressed' || '' }}', '${{ inputs.config_dir != '' && format('--config-dir={0}', inputs.config_dir) || '' }}'. inputs.config_dir is free text, so it allows arbitrary command injection.

Locations:

- `action.yml:75`

### script-injection (severity: high)

Rule (a): step 'Display documentation link if failed' puts an input directly into the run script: echo "${{ inputs.docs_link }}".

Locations:

- `action.yml:84`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.head_sha }}" appears directly in run: block of step "Merge PR changes onto base"; move to env: map

Locations:

- `action.yml:54`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.base_sha }}" appears directly in run: block of step "Merge PR changes onto base"; move to env: map

Locations:

- `action.yml:55`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.base_sha }}" appears directly in run: block of step "Merge PR changes onto base"; move to env: map

Locations:

- `action.yml:56`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.head_sha }}" appears directly in run: block of step "Merge PR changes onto base"; move to env: map

Locations:

- `action.yml:57`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.base_sha }}" appears directly in run: block of step "Build and run BC-linter"; move to env: map

Locations:

- `action.yml:74`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.suppression == 'true' && '--suppressed' || '' }}" appears directly in run: block of step "Build and run BC-linter"; move to env: map

Locations:

- `action.yml:76`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.docs_link }}" appears directly in run: block of step "Display documentation link if failed"; move to env: map

Locations:

- `action.yml:83`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, static-inline-injection

**Notes:**

Pinned both actions/checkout@v4 uses to 11d5960a326750d5838078e36cf38b85af677262. Changed the pytorch/test-infra checkout from ref: main to the upstream commit ea70af48484d8014dbd54545d7984c0ebeb1ecbd. Moved all ${{ }} expressions in run blocks (head_sha, base_sha, new_head_sha, suppression, config_dir, docs_link) into env: and referenced them quoted. Optional --suppressed/--config-dir flags are now built via a bash array (safe under set -u), preserving upstream argument semantics.

