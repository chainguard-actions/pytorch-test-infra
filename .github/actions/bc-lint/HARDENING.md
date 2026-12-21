<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--bc-lint/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--bc-lint/v20261218-182821** was hardened automatically. 11 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): 'Merge PR changes onto base' step interpolates input expressions directly in run script, e.g. `git fetch origin "${{ inputs.head_sha }}"`, `git reset --hard "${{ inputs.base_sha }}"`, `git merge "${{ inputs.head_sha }}"`. Move to env vars and reference as "$HEAD_SHA"/"$BASE_SHA".

Locations:

- `action.yml:54`

### script-injection (severity: high)

Rule (a): 'Build and run BC-linter' step interpolates expressions directly in run script: `--base-commit=${{ inputs.base_sha }}`, `--head-commit=${{ steps.merge_changes.outputs.new_head_sha }}`, `${{ inputs.suppression == 'true' && '--suppressed' || '' }}`, `${{ inputs.config_dir != '' && format('--config-dir={0}', inputs.config_dir) || '' }}`.

Locations:

- `action.yml:74`

### script-injection (severity: high)

Rule (a): 'Display documentation link if failed' step interpolates `echo "${{ inputs.docs_link }}"` directly in run script.

Locations:

- `action.yml:83`

### unpinned-uses (severity: high)

Composite steps use tag refs instead of commit SHAs: `uses: actions/checkout@v4` (line 30) and `uses: actions/checkout@v4` (line 39).

Locations:

- `action.yml:30`
- `action.yml:39`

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

**Fixes applied:** script-injection, unpinned-uses, static-inline-injection

**Notes:**

Both actions/checkout@v4 uses are now pinned to 11d5960a326750d5838078e36cf38b85af677262 (# v4). All ${{ }} expressions in run: blocks (merge, build/run, docs link steps) moved to step env: and referenced as quoted shell vars. The optional --suppressed and --config-dir flags are now built with a bash array (set -u safe expansion), so they behave the same as upstream's conditional expressions. Nothing was run to test these changes.

