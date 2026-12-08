#!/bin/sh
# Install or update ub-mode: link the gate commands into ~/.local/bin, fetch the
# companion tools listed in tools.list, build their virtualenvs, then report
# toolchain state. Safe to rerun; every step overwrites or skips.
#
#   ./install.sh
#   UB_SKILL_DIR="$HOME/.pi/agent/skills" ./install.sh
#
# UB_TOOLS_DIR (default ~/tools), UB_BIN_DIR (default ~/.local/bin) and
# UB_PYTHON (interpreter for the virtualenvs) override the defaults.
set -e

REPO=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
BIN="${UB_BIN_DIR:-$HOME/.local/bin}"
TOOLS="${UB_TOOLS_DIR:-$HOME/tools}"

os_name() { uname -s 2>/dev/null || echo unknown; }

# The companion tools declare requires-python >= 3.11; a venv built from 3.9
# fails later, inside pip, with a message that hides the real cause.
python_ok() { "$1" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)' >/dev/null 2>&1; }

die_python() {
  echo "error: ub-mode needs Python >= 3.11, and none was found on PATH." >&2
  case "$(os_name)" in
    Darwin)
      echo "  brew install python@3.12    # or: uv python install 3.12" >&2
      ;;
    Linux)
      if command -v apt-get >/dev/null 2>&1; then
        echo "  sudo apt install python3 python3-venv python3-pip" >&2
      elif command -v dnf >/dev/null 2>&1; then
        echo "  sudo dnf install python3 python3-pip" >&2
      elif command -v pacman >/dev/null 2>&1; then
        echo "  sudo pacman -S python python-pip" >&2
      else
        echo "  install python3 >= 3.11 together with venv and pip" >&2
      fi
      ;;
    *)
      echo "  install python3 >= 3.11 together with venv and pip" >&2
      ;;
  esac
  echo "  then rerun; UB_PYTHON=/path/to/python3.12 forces a specific one." >&2
  exit 1
}

pick_python() {
  if [ -n "${UB_PYTHON:-}" ]; then
    if python_ok "$UB_PYTHON"; then
      echo "$UB_PYTHON"
      return 0
    fi
    return 1
  fi
  if command -v python3 >/dev/null 2>&1 && python_ok python3; then
    echo python3
    return 0
  fi
  for c in python3.13 python3.12 python3.11; do
    if command -v "$c" >/dev/null 2>&1 && python_ok "$c"; then
      echo "$c"
      return 0
    fi
  done
  return 1
}

tool_names() {
  while read -r name rest; do
    case "$name" in
      '' | \#*) continue ;;
    esac
    echo "$name"
  done <"$REPO/tools.list"
}

PY=$(pick_python) || die_python

mkdir -p "$TOOLS" "$BIN"

# Link the gate commands first: ub-doctor runs at the end of this script and
# finds them through PATH.
for f in "$REPO"/bin/*; do
  name=$(basename "$f")
  ln -sf "$f" "$BIN/$name"
  echo "linked $BIN/$name"
done
# Superseded by this script; drop the link left by older installs.
rm -f "$BIN/ub-update"

# tools.list is the single source of truth for what to fetch and how to build
# it: kind python gets a virtualenv, clojure is used through the JVM.
while read -r name repo kind; do
  case "$name" in
    '' | \#*) continue ;;
  esac
  dest="$TOOLS/$name"
  if [ -d "$dest/.git" ]; then
    echo "== $name (pull)"
    git -C "$dest" pull -q --ff-only
  else
    echo "== $name (clone)"
    git clone -q "$repo" "$dest"
  fi
  if [ "$kind" = python ] && [ ! -x "$dest/.venv/bin/python" ]; then
    echo "== $name venv ($PY)"
    if ! "$PY" -m venv "$dest/.venv"; then
      echo "error: could not create a virtualenv for $name." >&2
      echo "  Debian/Ubuntu: sudo apt install python3-venv" >&2
      echo "  Fedora: sudo dnf install python3-libs" >&2
      exit 1
    fi
    "$dest/.venv/bin/pip" install -q -e "$dest"
  fi
done <"$REPO/tools.list"

# mutator imports crapper at runtime, so crapper must resolve inside the
# mutator virtualenv as well.
echo "== mutator -> crapper"
"$TOOLS/mutator/.venv/bin/pip" install -q -e "$TOOLS/crapper"

# Global entry point for uml-viewer's per-project installer. That script is
# zsh, so Linux users without zsh lose the viewer, not the gates.
if [ -f "$TOOLS/uml-viewer/scripts/get-uml-viewer" ]; then
  ln -sf "$TOOLS/uml-viewer/scripts/get-uml-viewer" "$BIN/get-uml-viewer"
  if ! command -v zsh >/dev/null 2>&1; then
    echo "NOTE: get-uml-viewer needs zsh; install zsh to use uml-viewer (gates do not need it)."
  fi
fi

echo "== python coverage"
# crapper runs the project's python3, so coverage has to be importable from
# that interpreter, not only from the virtualenvs.
cov_py=python3
command -v python3 >/dev/null 2>&1 || cov_py="$PY"
if "$cov_py" -c 'import coverage' 2>/dev/null; then
  echo "coverage $("$cov_py" -c 'import coverage; print(coverage.__version__)')"
else
  # --user keeps the system site-packages clean; --break-system-packages only
  # where PEP 668 refuses the plain install.
  if "$cov_py" -m pip install -q --user coverage 2>/dev/null ||
    "$cov_py" -m pip install -q --user --break-system-packages coverage 2>/dev/null; then
    echo "coverage $("$cov_py" -c 'import coverage; print(coverage.__version__)')"
  else
    echo "WARN: coverage is not installed for $cov_py."
    echo "      Python gates read 0% coverage, which inflates every CRAP score."
    case "$(os_name)" in
      Darwin) echo "      brew install python && $cov_py -m pip install --user coverage" ;;
      *) echo "      sudo apt install python3-coverage python3-pip   # Debian/Ubuntu" ;;
    esac
  fi
fi

echo "== clojure"
if command -v clj >/dev/null 2>&1; then
  clj --version
else
  case "$(os_name)" in
    Darwin) echo "clj missing: brew tap clojure/tools && brew install clojure/tools/clojure" ;;
    *) echo "clj missing: sudo apt install clojure   # Debian/Ubuntu; see clojure.org/guides/install_clojure" ;;
  esac
fi

echo "== versions"
{
  echo "# ub-mode companion tools"
  echo "# upstream repositories: see tools.list  (no tags; pin by commit)"
  for t in $(tool_names); do
    printf '%-10s %s  %s\n' "$t" \
      "$(git -C "$TOOLS/$t" rev-parse --short HEAD)" \
      "$(git -C "$TOOLS/$t" log -1 --format=%ad --date=short)"
  done
} > "$TOOLS/VERSIONS.md"
cat "$TOOLS/VERSIONS.md"

if [ -n "${UB_SKILL_DIR:-}" ]; then
  mkdir -p "$UB_SKILL_DIR"
  ln -sfn "$REPO" "$UB_SKILL_DIR/ub-mode"
  echo "linked $UB_SKILL_DIR/ub-mode -> $REPO"
fi

if [ -x "$BIN/ub-doctor" ]; then
  echo
  # The first install runs before $BIN is on PATH, so put it there for the
  # doctor's own command -v checks.
  PATH="$BIN:$PATH" "$BIN/ub-doctor"
fi

case ":$PATH:" in
  *":$BIN:"*) ;;
  *)
    case "${SHELL:-}" in
      */zsh) profile="$HOME/.zshrc" ;;
      *)
        if [ "$(os_name)" = Darwin ]; then
          profile="$HOME/.bash_profile"
        else
          profile="$HOME/.bashrc"
        fi
        ;;
    esac
    echo
    echo "NOTE: $BIN is not on PATH. Add this to $profile:"
    echo "      export PATH=\"$BIN:\$PATH\""
    ;;
esac

echo "done"
