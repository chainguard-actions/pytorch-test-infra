#!/bin/bash
# Fake conda used by the tests so the action's shell logic can be exercised
# without downloading miniconda or real conda packages.
echo "conda $*" >> /tmp/fake-conda.log
case "$1" in
  info)
    echo "     active environment : base"
    echo "       base environment : /opt/fake-conda  (writable)"
    ;;
  --version)
    echo "conda 24.7.1"
    ;;
  clean|config|install|uninstall|list)
    ;;
  create)
    prefix=""
    prev=""
    for a in "$@"; do
      if [ "$prev" = "--prefix" ]; then prefix="$a"; fi
      prev="$a"
    done
    if [ -n "$prefix" ]; then mkdir -p "$prefix"; fi
    echo "$*" >> /tmp/fake-conda-create.log
    ;;
  run)
    shift
    # strip run options: --no-capture-output, -p PREFIX
    while [ $# -gt 0 ]; do
      case "$1" in
        --no-capture-output) shift ;;
        -p|--prefix) shift 2 ;;
        *) break ;;
      esac
    done
    case "$*" in
      *"pip install"*)
        echo "fake pip install: $*"
        exit 0
        ;;
      *pytorch_pkg_helpers*)
        echo "export FAKE_PKG_HELPERS=1"
        echo "export BUILD_VERSION=0.0.0"
        exit 0
        ;;
    esac
    exec "$@"
    ;;
  *)
    ;;
esac
exit 0
