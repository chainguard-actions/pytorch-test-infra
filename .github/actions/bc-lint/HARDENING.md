<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--bc-lint/v20261215-213929

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--bc-lint/v20261215-213929** was hardened automatically. 11 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two composite steps pin actions to a mutable tag instead of a full 40-character commit SHA: 'uses: actions/checkout@v4' on line 30 and again on line 39.

Locations:

- `action.yml:30`
- `action.yml:39`

### script-injection (severity: high)

Rule (a): in the 'Merge PR changes onto base' step, inputs.head_sha and inputs.base_sha are written straight into the run: script as ${{ }} expressions, e.g. 'git fetch origin "${{ inputs.head_sha }}"', 'git reset --hard "${{ inputs.base_sha }}"' and 'git merge "${{ inputs.head_sha }}"'. The double quotes don't help, because the value is substituted into the script text before the shell runs. Fix: pass the values through env: and use them as "$HEAD_SHA" / "$BASE_SHA".

Locations:

- `action.yml:54`

### script-injection (severity: high)

Rule (a): in the 'Build and run BC-linter' step, expressions are written straight into the run: script with no quotes: '--base-commit=${{ inputs.base_sha }}', '--head-commit=${{ steps.merge_changes.outputs.new_head_sha }}', the suppression expression, and '${{ inputs.config_dir != '' && format('--config-dir={0}', inputs.config_dir) || '' }}'. The free-form config_dir input in particular allows arbitrary command injection. Fix: pass the values through env: and expand them double-quoted, using the ${VAR:+"$VAR"} form for optional arguments.

Locations:

- `action.yml:74`

### script-injection (severity: high)

Rule (a): in the 'Display documentation link if failed' step, the input is written straight into the script: 'echo "${{ inputs.docs_link }}"'. Fix: pass it through env: and use echo "$DOCS_LINK".

Locations:

- `action.yml:83`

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

Pinned both actions/checkout@v4 uses to 11d5960a326750d5838078e36cf38b85af677262 (# v4). Moved every ${{ }} expression out of run: scripts into env: (HEAD_SHA, BASE_SHA, NEW_HEAD_SHA, SUPPRESSION, CONFIG_DIR, DOCS_LINK), all expanded double-quoted. The optional --suppressed and --config-dir flags are built with a bash array that is empty when unused and expanded with ${arr[@]+...}, which is safe under set -u. Each one is a single argument, as before.

