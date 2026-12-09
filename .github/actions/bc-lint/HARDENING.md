<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--bc-lint/v20261208-194157

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--bc-lint/v20261208-194157** was hardened automatically. 11 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): in the 'Merge PR changes onto base' step, input expressions are pasted straight into the run: script, e.g. `git fetch origin "${{ inputs.head_sha }}"`, `git reset --hard "${{ inputs.base_sha }}"` and `git merge "${{ inputs.head_sha }}"`. Since the value is inserted before the shell runs, a crafted head_sha or base_sha can run commands. Fix: pass the inputs through env: (e.g. HEAD_SHA, BASE_SHA) and use "$HEAD_SHA" and "$BASE_SHA" in the script.

Locations:

- `action.yml:51`
- `action.yml:52`
- `action.yml:53`
- `action.yml:54`

### script-injection (severity: high)

Rule (a): in the 'Build and run BC-linter' step, expressions are inserted unquoted into the run: script: `--base-commit=${{ inputs.base_sha }}`, `--head-commit=${{ steps.merge_changes.outputs.new_head_sha }}`, `${{ inputs.suppression == 'true' && '--suppressed' || '' }}` and `${{ inputs.config_dir != '' && format('--config-dir={0}', inputs.config_dir) || '' }}`. A crafted base_sha or config_dir can run shell commands. Fix: move these values into env: variables, quote them in the script (e.g. "--base-commit=$BASE_SHA"), and add the optional flags only when set, using a shell conditional.

Locations:

- `action.yml:71`
- `action.yml:72`
- `action.yml:73`
- `action.yml:74`

### script-injection (severity: high)

Rule (a): in the 'Display documentation link if failed' step, `echo "${{ inputs.docs_link }}"` pastes the input straight into the run: script. Fix: pass it through env: (DOCS_LINK) and use echo "$DOCS_LINK".

Locations:

- `action.yml:80`

### unpinned-uses (severity: high)

Composite steps pin actions to a mutable tag instead of a full commit SHA: `uses: actions/checkout@v4` (step 'Checkout pytorch/test-infra repository') and `uses: actions/checkout@v4` (step 'Checkout ${{ inputs.repo }}'). Pin both to a 40-character commit SHA.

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

Pinned both actions/checkout@v4 references to 11d5960a326750d5838078e36cf38b85af677262 (# v4). Moved inputs.head_sha/base_sha into env (HEAD_SHA/BASE_SHA) in the merge step. In the BC-linter step, moved base_sha, new_head_sha, suppression and config_dir into env; the optional --suppressed and --config-dir=... flags are now added through a bash array only when set (expanded so it still works under set -u when the array is empty), and the commit arguments are quoted. Moved docs_link into env as DOCS_LINK.

