#!/usr/bin/env bash
# Shim for the Windows-only "powershell" shell on a Linux act runner.
# act invokes: powershell -command ". '/path/to/script.ps1'"
# The shim records each script that the action asks to run, then executes it
# under pwsh (if available) with Windows-only CIM cmdlets stubbed to return
# no sessions. Without pwsh it only records the script.
set -u
LOG="${PWSH_SHIM_LOG:-/tmp/powershell-shim.log}"
cmd=""
prev=""
for arg in "$@"; do
  case "$prev" in
    -command|-Command|-c) cmd="$arg" ;;
  esac
  prev="$arg"
done
# act may pass either ". '/path/x.ps1'" or ". /path/x.ps1" (unquoted).
script="$(printf '%s' "$cmd" | sed -e 's/^[[:space:]]*\.[[:space:]]*//' -e "s/^['\"]//" -e "s/['\"][[:space:]]*\$//" -e 's/[[:space:]]*$//')"
if [ -z "$script" ] || [ ! -f "$script" ]; then
  # Fallback: find any token ending in .ps1 across all args
  for arg in "$@"; do
    for tok in $arg; do
      tok="${tok#\'}"; tok="${tok%\'}"; tok="${tok#\"}"; tok="${tok%\"}"
      case "$tok" in
        *.ps1) if [ -f "$tok" ]; then script="$tok"; fi ;;
      esac
    done
  done
fi
if [ -z "$script" ] || [ ! -f "$script" ]; then
  echo "shim: could not find script in args: $*" >&2
  exit 1
fi
{
  echo "=== SCRIPT $script ==="
  cat "$script"
  echo
  echo "=== END ==="
} >> "$LOG"

if command -v pwsh >/dev/null 2>&1; then
  prelude="$(mktemp --suffix=.ps1)"
  cat > "$prelude" <<'EOF'
function Get-CimInstance { [CmdletBinding()] param([string]$ClassName, [string]$Filter) }
function Get-CimAssociatedInstance { [CmdletBinding()] param([Parameter(ValueFromPipeline=$true)]$InputObject, [string]$Association) process { } }
EOF
  pwsh -NoProfile -NonInteractive -Command ". '$prelude'; . '$script'"
  rc=$?
  echo "=== RC $rc (pwsh) ===" >> "$LOG"
  exit $rc
fi
echo "=== RC 0 (no pwsh, recorded only) ===" >> "$LOG"
exit 0
