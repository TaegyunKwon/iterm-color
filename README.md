# iTerm2 Workspace Indicator

A zsh utility that automatically decorates iTerm2 tabs.
Displays the current repo/directory + branch in the tab title and lets you customize colors and badges.

## Features

- **Auto tab title**: Shows `repo [branch]` or directory path automatically
- **Tool detection**: Appends `| Claude` or `| Codex` to the tab title when detected
- **Manual customization**: Set tab title, color, and badge via commands

## Setup

```bash
./setup.sh
```

The setup script will:
1. Add a source line to `~/.zshrc`
2. Disable Oh My Zsh auto title (`DISABLE_AUTO_TITLE="true"`)

After setup, open a new terminal or run `source ~/.zshrc`.

### Persistent tab title (recommended)

By default, apps like `claude` or `codex` can overwrite the tab title while running.
To make `tt` titles persist even during these apps:

1. Open **iTerm2 > Settings > Profiles > General**
2. In the **Title** dropdown, select **"Session Name"**
3. Done — `tt` titles now survive any app that changes the terminal title

## Commands

### `tt` - Tab Title

```bash
tt "My Project"    # Set tab title to "My Project"
tt                 # Reset to auto mode (repo [branch])
```

### `tc` - Tab Color

```bash
tc red             # Apply a preset color
tc 255 100 50      # Set color with RGB values
tc list            # Show available colors
tc                 # Reset color
```

**Preset colors**: `red`, `orange`, `yellow`, `green`, `cyan`, `blue`, `purple`, `pink`, `gray`, `white`

### `badge` - Background Watermark

```bash
badge "SORI"       # Show a watermark on the tab background
badge              # Clear the watermark
```

### `mark` - All-in-One

```bash
mark "SORI dev" purple   # Set title + color + badge at once
mark "API" red           # Color defaults to blue if omitted
mark                     # Reset everything
```

## Examples

```bash
# API server tab
mark "API Server" red

# ML training tab
mark "ML Training" purple

# Frontend tab
mark "Web App" green

# Mix and match
tt "Score Editor"
tc cyan
badge "Editor"

# Reset all
mark
```

## Uninstall

1. Remove these lines from `~/.zshrc`:

```bash
# iTerm2 Workspace Indicator
source "/path/to/SOR./iterm2-workspace.zsh"
```

2. (Optional) Remove `DISABLE_AUTO_TITLE="true"` as well

3. Open a new terminal to apply.
