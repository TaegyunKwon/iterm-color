# =============================================================
#  iTerm2 Workspace Indicator
#  - Auto-displays repo/directory + branch in tab title
#  - Customize tabs with tt, tc, wt, badge, mark commands
#
#  Install:
#    1. source this file from your .zshrc
#       echo 'source "/path/to/iterm-color/iterm-color.zsh"' >> ~/.zshrc
#       Or run: ./scripts/iterm2-workspace/setup.sh
#    2. iTerm2 > Settings > Profiles > General > Title:
#       set to "Session Name" (so apps like claude can't override it)
# =============================================================

# Skip if not running in iTerm2
if [[ "$TERM_PROGRAM" != "iTerm.app" ]]; then
  return 0 2>/dev/null || exit 0
fi

# --- iTerm2 Escape Sequence Helpers ---

_iterm2_set_tab_color() {
  printf "\033]6;1;bg;red;brightness;%d\a" "$1"
  printf "\033]6;1;bg;green;brightness;%d\a" "$2"
  printf "\033]6;1;bg;blue;brightness;%d\a" "$3"
}

_iterm2_reset_tab_color() {
  printf "\033]6;1;bg;*;default\a"
}

_iterm2_set_tab_title() {
  # Standard OSC 1 (apps can override this)
  printf "\033]1;%s\a" "$1"
  # iTerm2 Session Name (apps cannot override this)
  # Requires: iTerm2 > Settings > Profiles > General > Title = "Session Name"
  printf "\033]1337;SetUserVar=%s=%s\a" "sessionTitle" "$(printf '%s' "$1" | base64)"
}

_iterm2_set_window_title() {
  # OSC 2: set window title
  printf "\033]2;%s\a" "$1"
}

_iterm2_set_badge() {
  printf "\033]1337;SetBadgeFormat=%s\a" "$(echo -n "$1" | base64)"
}

_iterm2_set_bg() {
  printf "\033]11;#%02x%02x%02x\a" "$1" "$2" "$3"
}

_iterm2_reset_bg() {
  # OSC 111: reset background to profile default
  printf "\033]111\a"
}

# --- Color Presets ---
typeset -gA _TAB_COLORS
_TAB_COLORS=(
  red       "220,60,60"
  orange    "230,140,30"
  yellow    "220,200,50"
  green     "60,180,75"
  cyan      "70,200,200"
  blue      "65,105,225"
  purple    "149,97,226"
  pink      "230,100,180"
  gray      "128,128,128"
  white     "240,240,240"
)

# --- Background Tint Presets (dark versions for readability) ---
typeset -gA _TAB_BG_COLORS
_TAB_BG_COLORS=(
  red       "248,228,228"
  orange    "248,238,224"
  yellow    "248,246,224"
  green     "228,248,232"
  cyan      "224,244,248"
  blue      "228,232,252"
  purple    "238,228,252"
  pink      "248,228,238"
  gray      "234,234,234"
  white     "250,250,250"
)

# --- tc: Tab Color ---
# Usage: tc red | tc 255 100 50 | tc (reset)
tc() {
  if [[ $# -eq 0 ]]; then
    _iterm2_reset_tab_color
    _iterm2_reset_bg
    unset _ITERM2_CUSTOM_COLOR
    return
  fi
  if [[ $# -eq 1 ]]; then
    if [[ "$1" == "help" || "$1" == "-h" ]]; then
      echo "Usage: tc [color|R G B]   set tab color"
      echo "       tc                  reset"
      echo "       tc list             show colors"
      echo "See also: tt (tab title), wt (window title)"
      return
    fi
    if [[ "$1" == "list" || "$1" == "-l" ]]; then
      echo "Available colors:"
      local rgb r g b
      for name in ${(ko)_TAB_COLORS}; do
        rgb="${_TAB_COLORS[$name]}"
        r=${rgb%%,*}; g=${${rgb#*,}%%,*}; b=${rgb##*,}
        printf "  \033[38;2;%d;%d;%dm%-10s\033[0m  (%s)\n" "$r" "$g" "$b" "$name" "$rgb"
      done
      return
    fi
    local rgb="${_TAB_COLORS[$1]}"
    if [[ -n "$rgb" ]]; then
      local r=${rgb%%,*} g=${${rgb#*,}%%,*} b=${rgb##*,}
      _iterm2_set_tab_color "$r" "$g" "$b"
      local bg_rgb="${_TAB_BG_COLORS[$1]}"
      if [[ -n "$bg_rgb" ]]; then
        _iterm2_set_bg "${bg_rgb%%,*}" "${${bg_rgb#*,}%%,*}" "${bg_rgb##*,}"
      fi
      export _ITERM2_CUSTOM_COLOR="$1"
    else
      echo "Unknown color: $1"
      echo "Available: ${(ko)_TAB_COLORS}"
      echo "Or use: tc R G B"
      return 1
    fi
  elif [[ $# -eq 3 ]]; then
    _iterm2_set_tab_color "$1" "$2" "$3"
    # Pastel tint: blend 90% white + 10% input color
    _iterm2_set_bg "$(( 230 + $1 * 20 / 255 ))" "$(( 230 + $2 * 20 / 255 ))" "$(( 230 + $3 * 20 / 255 ))"
    export _ITERM2_CUSTOM_COLOR="rgb($1,$2,$3)"
  else
    echo "Usage: tc [color|R G B]   set color"
    echo "       tc                  reset"
    echo "       tc list             show colors"
    return 1
  fi
}

# --- tt: Tab Title ---
# Usage: tt "My Project" | tt (reset to auto)
tt() {
  if [[ $# -eq 1 && ( "$1" == "help" || "$1" == "-h" ) ]]; then
    echo "Usage: tt [title]     set tab title"
    echo "       tt             reset to auto"
    echo "See also: wt (window title), tc (tab color)"
    return
  fi
  if [[ $# -eq 0 ]]; then
    unset _ITERM2_CUSTOM_TITLE
    _iterm2_auto_title
    echo "Title: auto mode"
  else
    export _ITERM2_CUSTOM_TITLE="$*"
    _iterm2_set_tab_title "$*"
  fi
}

# --- wt: Window Title ---
# Usage: wt "My Window" | wt (reset)
wt() {
  if [[ $# -eq 1 && ( "$1" == "help" || "$1" == "-h" ) ]]; then
    echo "Usage: wt [title]     set window title"
    echo "       wt             reset"
    echo "See also: tt (tab title), tc (tab color)"
    return
  fi
  if [[ $# -eq 0 ]]; then
    unset _ITERM2_CUSTOM_WINDOW_TITLE
    _iterm2_set_window_title ""
    echo "Window title: reset"
  else
    export _ITERM2_CUSTOM_WINDOW_TITLE="$*"
    _iterm2_set_window_title "$*"
  fi
}

# --- badge: Background Watermark ---
# Usage: badge "SORI" | badge (clear)
badge() {
  if [[ $# -eq 0 ]]; then
    _iterm2_set_badge ""
  else
    _iterm2_set_badge "$*"
  fi
}

# --- mark: Set title + color + badge at once ---
# Usage: mark "SORI dev" purple | mark (clear all)
mark() {
  if [[ $# -eq 0 ]]; then
    tt
    tc
    badge
    return
  fi
  local title="$1"
  local color="${2:-blue}"
  tt "$title"
  tc "$color"
  badge "$title"
}

# --- Auto Title: repo[branch] or directory ---
_iterm2_auto_title() {
  if [[ -n "$_ITERM2_CUSTOM_TITLE" ]]; then
    _iterm2_set_tab_title "$_ITERM2_CUSTOM_TITLE"
    return
  fi

  local title
  if git rev-parse --is-inside-work-tree &>/dev/null; then
    local repo=$(basename "$(git rev-parse --show-toplevel 2>/dev/null)")
    local branch=$(git symbolic-ref --short HEAD 2>/dev/null \
                    || git describe --tags --exact-match 2>/dev/null \
                    || echo "detached")
    title="${repo} [${branch}]"
  else
    title="${PWD/#$HOME/~}"
  fi
  _iterm2_set_tab_title "$title"
}

# --- Auto-detect tool in preexec ---
_iterm2_preexec() {
  if [[ -n "$_ITERM2_CUSTOM_TITLE" ]]; then
    _iterm2_set_tab_title "$_ITERM2_CUSTOM_TITLE"
    return
  fi

  local cmd="${1%% *}"
  local suffix=""
  case "$cmd" in
    claude) suffix=" | Claude" ;;
    codex)  suffix=" | Codex" ;;
  esac

  if [[ -n "$suffix" ]]; then
    local dir
    if git rev-parse --is-inside-work-tree &>/dev/null; then
      dir=$(basename "$(git rev-parse --show-toplevel 2>/dev/null)")
    else
      dir="${PWD##*/}"
    fi
    _iterm2_set_tab_title "${dir}${suffix}"
  fi
}

# --- Register hooks ---
autoload -Uz add-zsh-hook
add-zsh-hook precmd  _iterm2_auto_title
add-zsh-hook preexec _iterm2_preexec
