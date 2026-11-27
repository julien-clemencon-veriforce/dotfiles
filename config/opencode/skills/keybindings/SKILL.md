---
name: keybindings
description: Answer "how do I ... in herdr / nvim" with the exact keyboard shortcut from Julien's own dotfiles, plus a link to where it's defined. Use whenever the user asks for a shortcut, keybinding, keymap or "what key does X" in herdr (panes, tabs, workspaces, splits, resize, copy mode) or Neovim/LazyVim (windows, buffers, explorer/file tree, pickers, git, LSP, search), even when they don't name the tool, e.g. "how do I move to the left pane", "how do I show gitignored files in the filetree", "what's the key to zoom a pane". Also use for "what does <key> do" lookups in either tool.
---

# Keybindings

Answer shortcut questions for herdr and Neovim from the user's actual config, not from memory. The user has remapped a lot (herdr prefix is `ctrl+space`, not the default `ctrl+b`), so a generic answer is often wrong.

Dotfiles repo: `/Users/julien/Developer/dotfiles` (live-symlinked into `~/.config`).

## Answer format

Keep it short: the key first, then where it comes from.

```
**`ctrl+alt+left`** (`focus_pane_left`)

Defined in /Users/julien/Developer/dotfiles/config/herdr/config.toml:37
```

- Write keys the way the tool writes them. For herdr, expand `prefix` once so the sequence is clear ("`ctrl+space`, then `h`"). For nvim, `<leader>` is Space.
- Always give a `path:line` location. Use the repo file when the binding is set there; otherwise say it's a default and point to the source it came from (LazyVim file, plugin file, or herdr docs URL). Read the file to get the real line number; don't guess it.
- If there are several bindings for the action, list them all on one line.
- If nothing is bound, say so, name the action/command so they can still run it (e.g. herdr action name, `:Cmd`, picker action), and show the line they would add to bind it.

## herdr

1. Read `config/herdr/config.toml`, `[keys]` section. A key set there replaces the default entirely; a list means alternatives. `prefix+x` means press the prefix, release, then `x`.
2. If the action isn't set there, it uses herdr's default. Get defaults for the installed version (don't rely on memory, they change between releases):

   ```sh
   v=$(herdr --version | awk '{print $2}')
   curl -fsSL "https://raw.githubusercontent.com/herdrdev/herdr/v$v/docs/next/website/src/data/config-reference.json" \
     | jq -r '.sections[] | select(.id=="keys") | .keys[] | "\(.key)\t\(.default)\t\(.description)"'
   ```

   For a default, link the human docs (https://herdr.dev/tui/docs/configuration/#keybindings), not the JSON, and mention that it can be overridden in `config/herdr/config.toml` under `[keys]`.

   Some actions only exist inside a mode (`navigate_*` in navigate mode, copy-mode keys after `prefix+[`); mention the mode.
3. Users phrase things differently from action names: "left pane" → `focus_pane_left`, "split side by side" → `split_vertical` (herdr's vertical = side by side, horizontal = stacked), "session" → workspace, "window" → tab.

## Neovim (LazyVim)

Where bindings come from, in priority order:

1. The repo: `config/nvim/lua/config/keymaps.lua` and `config/nvim/lua/plugins/*.lua` (`keys = {...}`). Ignore `example.lua`; it's a disabled starter file.
2. LazyVim defaults: `~/.local/share/nvim/lazy/LazyVim/lua/lazyvim/config/keymaps.lua`, plus `keys` in `lazyvim/plugins/*.lua` and in enabled extras (listed in `config/nvim/lazyvim.json`, files under `lazyvim/plugins/extras/`).
3. Keys inside a plugin's own UI (explorer, pickers, lazygit, completion menu): the plugin source in `~/.local/share/nvim/lazy/<plugin>/`. The file tree is the snacks explorer; its window keys live in `snacks.nvim/lua/snacks/picker/config/sources.lua` (explorer) and `.../picker/config/defaults.lua` (shared picker keys).

To check what is actually bound (catches overrides and disabled maps), dump the effective global keymaps and grep them:

```sh
cd "${TMPDIR:-/tmp}" && nvim --headless -c "luafile <skill-dir>/scripts/nvim-keymaps.lua" 2>/dev/null | grep -i '<term>'
```

Output is `mode<TAB>lhs<TAB>desc<TAB>rhs`. It doesn't include buffer-local maps (LSP keys like `gd`, `<leader>ca`; explorer/picker window keys), so grep the sources for those. Once you know the key, grep its `desc` or lhs in the sources above to find the defining `path:line`.

Mention the mode when it isn't normal mode, and when a key only works in a specific window (e.g. "in the explorer, press `I`").
