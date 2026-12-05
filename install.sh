#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

# The Python installer is the documented one: it previews, asks first and offers every choice.
if command -v python3 >/dev/null 2>&1; then
    exec python3 "$ROOT/scripts/install.py" "$@"
fi

RACCON_BIN="$ROOT/crates/raccon/target/release/raccon"
if [ -x "$RACCON_BIN" ]; then
    exec "$RACCON_BIN" install "$@"
fi

if command -v raccon >/dev/null 2>&1; then
    exec raccon install "$@"
fi

echo 'Raccon Dots requires Python 3.11+ or a built raccon binary.' >&2
exit 1
