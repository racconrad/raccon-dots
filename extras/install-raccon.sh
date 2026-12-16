#!/bin/sh
# Builds the raccon binary from crates/raccon and installs it into ~/.local/bin.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
CRATE="$ROOT/crates/raccon"
TARGET="${XDG_CACHE_HOME:-$HOME/.cache}/raccon-dots/raccon-target"
command -v cargo >/dev/null 2>&1 || { echo 'cargo is required (pacman -S rust).' >&2; exit 1; }
cargo build --release --locked --bin raccon --manifest-path "$CRATE/Cargo.toml" --target-dir "$TARGET"
install -Dm755 "$TARGET/release/raccon" "$HOME/.local/bin/raccon"
echo "Installed $HOME/.local/bin/raccon"
