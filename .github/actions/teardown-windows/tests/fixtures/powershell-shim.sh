#!/bin/bash
# Shim for the "powershell" shell on a Linux act runner.
# act invokes: powershell -command ". '<script>.ps1'"
# We locate the script, keep a copy for assertions, and run it with pwsh,
# stubbing the Windows-only CIM cmdlets (they return nothing => no ssh users).
set -u
LOG=/tmp/powershell-shim.log
echo "powershell $*" >> "$LOG"
script=""
for a in "$@"; do
  p="${a#. }"
  p="${p//\'/}"
  p="${p//\"/}"
  case "$p" in
    *.ps1) script="$p" ;;
  esac
done
if [ -z "$script" ] || [ ! -f "$script" ]; then
  echo "shim: could not locate script in args: $*" >&2
  exit 97
fi
n=$(ls /tmp/powershell-shim-script-*.ps1 2>/dev/null | wc -l)
cp "$script" "/tmp/powershell-shim-script-$((n+1)).ps1"
STUBS='function Get-CimInstance { } ; function Get-CimAssociatedInstance { } ;'
pwsh -NoProfile -NonInteractive -Command "$STUBS . '$script'"
rc=$?
echo "rc=$rc" >> "$LOG"
exit $rc
