<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--bc-lint/v20261203-165915

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--bc-lint/v20261203-165915** was hardened automatically. 11 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a), step 'Merge PR changes onto base': `${{ inputs.head_sha }}` and `${{ inputs.base_sha }}` are pasted straight into the run: script. For example, line 51: `git fetch origin "${{ inputs.head_sha }}"`. The same happens on lines 52-54 (`git fetch origin "${{ inputs.base_sha }}"`, `git reset --hard "${{ inputs.base_sha }}"`, `git merge "${{ inputs.head_sha }}"`). GitHub fills in these values before the shell runs, so the double quotes don't protect them: an input containing `"` or `$(...)` will run as a command. Fix: pass the values in through env: (e.g. BASE_SHA, HEAD_SHA) and use "$BASE_SHA" / "$HEAD_SHA" in the script.

Locations:

- `action.yml:51`
- `action.yml:52`
- `action.yml:53`
- `action.yml:54`

### script-injection (severity: high)

Rule (a), step 'Build and run BC-linter': expressions are pasted straight into the run: script without quotes. Line 71: `--base-commit=${{ inputs.base_sha }}`. Line 72: `--head-commit=${{ steps.merge_changes.outputs.new_head_sha }}`. Line 73: `${{ inputs.suppression == 'true' && '--suppressed' || '' }}`. Line 74: `${{ inputs.config_dir != '' && format('--config-dir={0}', inputs.config_dir) || '' }}`. Through inputs.base_sha and inputs.config_dir, the caller can inject shell commands. Fix: move the values into env: variables and expand them double-quoted. For the optional flags, use the guarded form `${VAR:+"$VAR"}`.

Locations:

- `action.yml:71`
- `action.yml:72`
- `action.yml:73`
- `action.yml:74`

### script-injection (severity: high)

Rule (a), step 'Display documentation link if failed': line 80, `echo "${{ inputs.docs_link }}"`, pastes an input straight into the run: script. A crafted docs_link containing `"` or `$(...)` will run commands. Fix: pass it through env: as DOCS_LINK and use `echo "$DOCS_LINK"`.

Locations:

- `action.yml:80`

### unpinned-uses (severity: high)

Two composite steps use a version tag instead of a full commit SHA. Line 30: `uses: actions/checkout@v4`. Line 36: `uses: actions/checkout@v4`.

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

**Fixes applied:** script-injection, unpinned-uses, static-inline-injection

**Notes:**

Pinned both actions/checkout uses to 11d5960a326750d5838078e36cf38b85af677262 (v4). Moved every inputs/steps expression out of the run: scripts and into step env: entries (HEAD_SHA, BASE_SHA, NEW_HEAD_SHA, SUPPRESSION, CONFIG_DIR, DOCS_LINK). They are now expanded inside double quotes. The optional --suppressed and --config-dir flags are collected in a bash array, so each one is passed only when it applies, as before. The array is expanded with ${arr[@]+...} so it still works under set -u when empty.

