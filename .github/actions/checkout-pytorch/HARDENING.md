<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--checkout-pytorch/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--checkout-pytorch/v20261223-191820** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml loads the checkout action by the branch name 'main', not by a fixed commit. Whoever controls that branch can change the code this action runs. Failing refs: 'uses: pytorch/test-infra/.github/actions/checkout@main' (step 'Checkout PyTorch') and 'uses: pytorch/test-infra/.github/actions/checkout@main' (step 'Checkout PyTorch (try again)'). Fix: replace @main with the full 40-character commit SHA and add a comment naming the branch or tag.

Locations:

- `action.yml:75`
- `action.yml:127`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Both `uses: pytorch/test-infra/.github/actions/checkout@main` references in action.yml (steps 'Checkout PyTorch' and 'Checkout PyTorch (try again)') now point to commit f2fdb6c091426b150006c620ec46df6d1c252e55, with a '# main' comment. I chose the upstream_commit this mirror version was built from rather than today's main (872acef920b26af787fc98dcc89758919da70a41), so the nested checkout action matches the snapshot being published. I didn't confirm that .github/actions/checkout exists at that commit, though it's in the same repo the action was built from. Nothing was run to test the change.

