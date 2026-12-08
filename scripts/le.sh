#!/bin/sh
# Runs le.py with the first Python 3.8+ this computer has. macOS and Linux call it python3;
# Windows (Git Bash) usually has python or the py launcher, and python3 may be a Store stub.
here=$(dirname "$0")
for py in python3 python "py -3"; do
  if $py -c 'import sys; sys.exit(sys.version_info < (3, 8))' >/dev/null 2>&1; then
    exec $py "$here/le.py" "$@"
  fi
done
echo "[Learn Everything] Python 3.8 or newer was not found. Install it from https://www.python.org/downloads/"
exit 0
