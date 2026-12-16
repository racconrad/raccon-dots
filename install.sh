#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if command -v python3 >/dev/null 2>&1; then
    exec python3 "$ROOT/scripts/install.py" "$@"
fi

echo 'Raccon Dots requires Python 3.11+.' >&2
exit 1
