return {
  {
    "akinsho/bufferline.nvim",
    opts = function(_, opts)
      opts.highlights = opts.highlights or {}

      -- Let the terminal background show through every part of the buffer bar.
      local groups = {
        "fill",
        "background",
        "tab",
        "tab_selected",
        "tab_close",
        "tab_separator",
        "tab_separator_selected",
        "trunc_marker",
        "group_separator",
        "group_label",
        "offset_separator",
      }
      for _, name in ipairs({
        "buffer",
        "close_button",
        "separator",
        "indicator",
        "modified",
        "duplicate",
        "pick",
        "numbers",
        "diagnostic",
        "error",
        "error_diagnostic",
        "warning",
        "warning_diagnostic",
        "info",
        "info_diagnostic",
        "hint",
        "hint_diagnostic",
      }) do
        for _, suffix in ipairs({ "", "_visible", "_selected" }) do
          -- Indicators only exist for visible/selected buffers.
          if suffix ~= "" or name ~= "indicator" then
            groups[#groups + 1] = name .. suffix
          end
        end
      end
      for _, name in ipairs(groups) do
        opts.highlights[name] = vim.tbl_extend("force", opts.highlights[name] or {}, { bg = "NONE" })
      end
    end,
  },
}
