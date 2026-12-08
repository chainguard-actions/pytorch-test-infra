<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--bc-lint/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--bc-lint/v20261208-132919** was hardened automatically. 11 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a), step 'Merge PR changes onto base': caller inputs are pasted straight into the run: script, e.g. `git fetch origin "${{ inputs.head_sha }}"`, `git fetch origin "${{ inputs.base_sha }}"`, `git reset --hard "${{ inputs.base_sha }}"` and `git merge "${{ inputs.head_sha }}"`. A crafted value can break out of the quotes and run its own commands. Fix: pass the values in through env: variables and use them double-quoted.

Locations:

- `action.yml:51`

### script-injection (severity: high)

Rule (a), step 'Build and run BC-linter': expressions are pasted straight into the run: script and left unquoted: `--base-commit=${{ inputs.base_sha }}`, `--head-commit=${{ steps.merge_changes.outputs.new_head_sha }}`, `${{ inputs.suppression == 'true' && '--suppressed' || '' }}` and `${{ inputs.config_dir != '' && format('--config-dir={0}', inputs.config_dir) || '' }}`. The config_dir input is the riskiest because it is free text.

Locations:

- `action.yml:71`

### script-injection (severity: high)

Rule (a), step 'Display documentation link if failed': `echo "${{ inputs.docs_link }}"` pastes caller input straight into the run: script.

Locations:

- `action.yml:80`

### unpinned-uses (severity: high)

The composite steps use a version tag instead of a full commit SHA: `uses: actions/checkout@v4` on line 30 and `uses: actions/checkout@v4` on line 36.

Locations:

- `action.yml:30`
- `action.yml:36`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.head_sha }}" appears directly in run: block of step "Merge PR changes onto base"; move to env: map

Locations:

- `action.yml:51`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.base_sha }}" appears directly in run: block of step "Merge PR changes onto base"; move to env: map

Locations:

- `action.yml:52`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.base_sha }}" appears directly in run: block of step "Merge PR changes onto base"; move to env: map

Locations:

- `action.yml:53`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.head_sha }}" appears directly in run: block of step "Merge PR changes onto base"; move to env: map

Locations:

- `action.yml:54`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.base_sha }}" appears directly in run: block of step "Build and run BC-linter"; move to env: map

Locations:

- `action.yml:71`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.suppression == 'true' && '--suppressed' || '' }}" appears directly in run: block of step "Build and run BC-linter"; move to env: map

Locations:

- `action.yml:73`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.docs_link }}" appears directly in run: block of step "Display documentation link if failed"; move to env: map

Locations:

- `action.yml:80`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, static-inline-injection, unpinned-uses

**Notes:**

Both actions/checkout@v4 references are now pinned to 11d5960a326750d5838078e36cf38b85af677262 (# v4). Every ${{ }} expression in the three run: steps (head_sha, base_sha, new_head_sha, suppression, config_dir, docs_link) now comes in through the step's env: block and is used as a double-quoted shell variable. The optional --suppressed and --config-dir flags are built in a bash array, so a flag only appears when it is set. I treated config_dir as a single path and pass it as one argument. Upstream's unquoted version would have split a path containing spaces into several arguments. I did not run the action after these changes.

