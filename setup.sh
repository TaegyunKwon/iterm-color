#!/usr/bin/env bash
# =============================================================
#  iTerm2 Workspace Indicator installer
#  Installs iTerm2 tab customization tools.
#
#  Usage: ./scripts/iterm2-workspace/setup.sh
# =============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE_FILE="$SCRIPT_DIR/iterm2-workspace.zsh"
SOURCE_LINE="source \"$SOURCE_FILE\""
ZSHRC="$HOME/.zshrc"

# Colored output
green() { printf "\033[32m%s\033[0m\n" "$1"; }
yellow() { printf "\033[33m%s\033[0m\n" "$1"; }
red() { printf "\033[31m%s\033[0m\n" "$1"; }

echo "=== iTerm2 Workspace Indicator Setup ==="
echo

# Check macOS
if [[ "$(uname)" != "Darwin" ]]; then
  red "This tool requires macOS."
  exit 1
fi

# Check script file exists
if [[ ! -f "$SOURCE_FILE" ]]; then
  red "iterm2-workspace.zsh not found: $SOURCE_FILE"
  exit 1
fi

# Check if already configured in .zshrc
if grep -qF "iterm2-workspace.zsh" "$ZSHRC" 2>/dev/null; then
  yellow "Already configured in .zshrc. Updating path."
  # Replace existing line (may be sourcing from a different path)
  sed -i '' "/iterm2-workspace.zsh/c\\
$SOURCE_LINE" "$ZSHRC"
  green "Path updated."
else
  echo "" >> "$ZSHRC"
  echo "# iTerm2 Workspace Indicator" >> "$ZSHRC"
  echo "$SOURCE_LINE" >> "$ZSHRC"
  green "Added to .zshrc."
fi

# Disable Oh My Zsh auto title (if needed)
if grep -q 'DISABLE_AUTO_TITLE="true"' "$ZSHRC" 2>/dev/null; then
  green "DISABLE_AUTO_TITLE already set."
else
  yellow "Disabling Oh My Zsh auto title..."
  # Insert before Oh My Zsh source line
  if grep -q "oh-my-zsh.sh" "$ZSHRC"; then
    sed -i '' '/source.*oh-my-zsh.sh/i\
DISABLE_AUTO_TITLE="true"' "$ZSHRC"
  else
    echo 'DISABLE_AUTO_TITLE="true"' >> "$ZSHRC"
  fi
  green "DISABLE_AUTO_TITLE configured."
fi

echo
green "Setup complete!"
echo
echo "Available commands:"
echo "  tt \"title\"       Set tab title (no args = auto mode)"
echo "  tc red           Set tab color (tc list for options)"
echo "  tc 255 100 50    Set color with RGB values"
echo "  wt \"title\"       Set window title"
echo "  badge \"SORI\"     Set background watermark"
echo "  mark \"SORI\" blue Set title + color + badge at once"
echo
yellow "Open a new terminal or run 'source ~/.zshrc'."
