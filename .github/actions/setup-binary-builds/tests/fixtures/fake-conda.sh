#!/bin/bash
# Fake conda used by the tests: records every invocation and simulates the
# subcommands the action uses, so the action's own logic (artifact naming,
# python version handling, env exports) can be verified without a 1GB+
# miniconda install.
LOG=/tmp/fake-conda.log
echo "conda $*" >> "$LOG"
case "$1" in
  info)
    echo "     active environment : None"
    echo "       base environment : /opt/fake-conda  (writable)"
    ;;
  --version)
    echo "conda 24.7.1"
    ;;
  create)
    prev=""
    for arg in "$@"; do
      if [ "$prev" = "--prefix" ] || [ "$prev" = "-p" ]; then
        mkdir -p "$arg"
      fi
      prev="$arg"
    done
    ;;
  run)
    case "$*" in
      *pytorch_pkg_helpers*)
        echo "export FAKE_PKG_HELPERS=1"
        echo "export BUILD_VERSION=0.0.0"
        ;;
    esac
    ;;
  list)
    ;;
  *)
    ;;
esac
exit 0
