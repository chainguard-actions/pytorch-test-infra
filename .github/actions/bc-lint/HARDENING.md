<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--bc-lint/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--bc-lint/v20261211-003156** was hardened automatically. 11 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that reference actions by a mutable tag instead of a full 40-character commit SHA: line 30 'uses: actions/checkout@v4' and line 39 'uses: actions/checkout@v4'. The first checkout also pulls pytorch/test-infra at 'ref: main' (line 35), which is a moving branch.

Locations:

- `action.yml:30`
- `action.yml:39`

### script-injection (severity: high)

Rule (a): step 'Merge PR changes onto base' puts ${{ }} expressions straight into the run: script: 'git fetch origin "${{ inputs.head_sha }}"', 'git fetch origin "${{ inputs.base_sha }}"', 'git reset --hard "${{ inputs.base_sha }}"' and 'git merge "${{ inputs.head_sha }}" || MERGE_CONFLICT=1'. The double quotes don't help, because the expression is substituted into the script before the shell parses it. Pass the values through env: and use "$HEAD_SHA" / "$BASE_SHA" instead.

Locations:

- `action.yml:54`
- `action.yml:55`
- `action.yml:56`
- `action.yml:57`

### script-injection (severity: high)

Rule (a): step 'Build and run BC-linter' puts unquoted ${{ }} expressions straight into the run: script: '--base-commit=${{ inputs.base_sha }}', '--head-commit=${{ steps.merge_changes.outputs.new_head_sha }}', '${{ inputs.suppression == 'true' && '--suppressed' || '' }}' and '${{ inputs.config_dir != '' && format('--config-dir={0}', inputs.config_dir) || '' }}'. inputs.config_dir and inputs.base_sha are caller-controlled, so a crafted value can inject shell commands. Pass them through env: and expand them double-quoted, using the ${VAR:+"..."} form for the optional arguments.

Locations:

- `action.yml:74`
- `action.yml:75`
- `action.yml:76`
- `action.yml:77`

### script-injection (severity: high)

Rule (a): step 'Display documentation link if failed' puts an expression straight into the run: script: 'echo "${{ inputs.docs_link }}"'. A docs_link value containing quotes or $(...) would run as shell code. Pass it through env: and use echo "$DOCS_LINK".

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

Pinned both actions/checkout@v4 uses to 11d5960a326750d5838078e36cf38b85af677262. Pinned the pytorch/test-infra checkout ref from 'main' to the upstream commit 713d1fc226cdde70c2a4bfaf3e30d6e465acd240. Moved all ${{ }} expressions in run: blocks into env: (HEAD_SHA, BASE_SHA, NEW_HEAD_SHA, SUPPRESSION, CONFIG_DIR, DOCS_LINK). Optional --suppressed / --config-dir flags are now built in a bash array, so each flag is a separate argument and nothing is passed when they are unset (an empty-safe expansion is used for set -u).

