-- A global status line spans all splits, so use the terminal width.
local function at_least(columns)
  return function()
    return vim.o.columns >= columns
  end
end

local function filename(path, cond)
  return {
    "filename",
    path = path,
    cond = cond,
    symbols = { modified = "*", readonly = "[RO]" },
  }
end

local show_path = at_least(48)

return {
  "nvim-lualine/lualine.nvim",
  opts = {
    options = {
      icons_enabled = false,
      theme = "auto",
      component_separators = "",
      section_separators = "",
      disabled_filetypes = { statusline = { "alpha" } },
      globalstatus = true,
    },
    sections = {
      lualine_a = {
        { "mode", fmt = function(mode) return mode:sub(1, 1) end },
      },
      lualine_b = {
        {
          "branch",
          cond = at_least(68),
          fmt = function(branch)
            if vim.fn.strdisplaywidth(branch) > 22 then
              return vim.fn.strcharpart(branch, 0, 19) .. "..."
            end
            return branch
          end,
        },
        { "diff", cond = at_least(88) },
      },
      lualine_c = {
        filename(1, show_path),
        filename(0, function() return not show_path() end),
      },
      lualine_x = {
        {
          "diagnostics",
          sources = { "nvim_diagnostic" },
          sections = { "error", "warn" },
          symbols = { error = "E", warn = "W" },
          cond = at_least(36),
        },
      },
      lualine_y = { { "%S", padding = 0 }, { "location", fmt = vim.trim } },
      lualine_z = {},
    },
    inactive_sections = {
      lualine_a = {}, lualine_b = {}, lualine_c = { filename(0) },
      lualine_x = {}, lualine_y = {}, lualine_z = { "location" },
    },
  },
}
