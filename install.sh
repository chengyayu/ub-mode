#!/bin/sh
# Install ub-mode: link bin/ into ~/.local/bin, fetch the companion tools, then
# report toolchain state. Safe to rerun; every step overwrites or skips.
#
#   ./install.sh                          # tools + PATH entry points only
#   UB_SKILL_DIR=~/.agents/skills ./install.sh
#                                        # also link this repo as the ub-mode skill
#
# UB_TOOLS_DIR (default ~/tools) and UB_BIN_DIR (default ~/.local/bin) move the
# two destination directories.
set -e

REPO=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
BIN="${UB_BIN_DIR:-$HOME/.local/bin}"

mkdir -p "$BIN"
for f in "$REPO"/bin/*; do
  name=$(basename "$f")
  ln -sf "$f" "$BIN/$name"
  echo "linked $BIN/$name"
done

PATH="$BIN:$PATH" "$BIN/ub-update"

if [ -n "${UB_SKILL_DIR:-}" ]; then
  mkdir -p "$UB_SKILL_DIR"
  ln -sfn "$REPO" "$UB_SKILL_DIR/ub-mode"
  echo "linked $UB_SKILL_DIR/ub-mode -> $REPO"
fi

case ":$PATH:" in
  *":$BIN:"*) ;;
  *) echo "NOTE: $BIN is not on PATH. Add this to ~/.zshrc or ~/.bashrc:"
     echo "      export PATH=\"$BIN:\$PATH\"" ;;
esac
