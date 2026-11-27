-- Dump the effective global keymaps of the user's Neovim config as TSV: mode, lhs, desc, rhs.
-- Usage: nvim --headless -c "luafile /path/to/nvim-keymaps.lua"
-- Buffer-local maps (LSP, filetype, picker/explorer windows) are not included.

-- LazyVim sets its own keymaps on VeryLazy, which never fires in a headless session.
vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy" })

local leader = vim.g.mapleader or "\\"
local lines = {}
for _, mode in ipairs({ "n", "x", "s", "o", "i", "c", "t" }) do
  for _, map in ipairs(vim.api.nvim_get_keymap(mode)) do
    local lhs = map.lhs
    if lhs:sub(1, #leader) == leader then
      lhs = "<leader>" .. lhs:sub(#leader + 1)
    end
    local rhs = map.rhs or (map.callback and "<lua>") or ""
    lines[#lines + 1] = table.concat({ mode, lhs, map.desc or "", rhs }, "\t")
  end
end
io.stdout:write(table.concat(lines, "\n") .. "\n")
vim.cmd("qa!")
