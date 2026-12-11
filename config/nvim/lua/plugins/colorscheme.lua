return {
  {
    "bjarneo/lupine.nvim",
    name = "lupine",
    lazy = false,
    priority = 1000,
    opts = {
      -- Let Ghostty's pure white background show through, matching the terminal
      transparent = true,
      -- Floats (pickers, docs, lazy, mason) use Lupine's near-white instead of its #f0f0f0 grey
      -- Only comments stay italic
      styles = { floats = "normal", keywords = { italic = false } },
      on_highlights = function(hl, c)
        hl.Normal = { fg = "#000000" }
        hl.NormalNC = { fg = "#000000" }
        hl.EndOfBuffer = { fg = "#ffffff" }
        hl.CursorLine = { bg = "#f8f8f8" }
        hl.LspInlayHint = { fg = "#aaaaaa", bg = "NONE" }

        -- Transparent bufferline groups inherit the underlying tabline background.
        for _, name in ipairs({ "TabLine", "TabLineFill", "TabLineSel" }) do
          hl[name].bg = "NONE"
        end

        -- Menus (completion, which-key, noice cmdline) share the statusline grey, so lighten them by name
        for _, prefix in ipairs({ "Pmenu", "BlinkCmp", "Noice", "WhichKey", "Telescope" }) do
          for name, group in pairs(hl) do
            if type(group) == "table" and group.bg == c.bg_popup and vim.startswith(name, prefix) then
              group.bg = c.bg
            end
          end
        end
        -- floats use c.bg (#fafafa); make them match the white terminal background
        for _, group in pairs(hl) do
          if type(group) == "table" and group.bg == c.bg then
            group.bg = "#ffffff"
          end
        end
        hl.PmenuSel = { bg = c.selection }
        hl.PmenuMatchSel = { bg = c.selection, fg = c.blue }
      end,
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "lupine",
    },
  },
}
