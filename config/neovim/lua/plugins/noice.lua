local function prompt(label)
	return { icon = " " .. label .. " ", icon_hl_group = "PhosphorMode", title = "" }
end

return {
	"folke/noice.nvim",
	dependencies = { "MunifTanjim/nui.nvim" },
	opts = {
		-- Display the native command line so ranges, incsearch and Ctrl-O still work.
		cmdline = {
			opts = { win_options = { winhighlight = { FloatBorder = "FloatBorder" } } },
			format = {
				cmdline = prompt("CMD >"),
				search_down = prompt("FIND /"),
				search_up = prompt("FIND ?"),
				calculator = prompt("="),
				input = { icon = ">" },
				filter = false,
				lua = false,
				help = false,
			},
		},
		views = {
			cmdline_popup = {
				position = { row = "12%", col = "50%" },
				size = { width = "60%", min_width = 1 },
				border = { style = "single", padding = { 0, 0 } },
				win_options = { winhighlight = { Normal = "NormalFloat" } },
			},
		},
		messages = { enabled = false },
		notify = { enabled = false },
		popupmenu = { enabled = false },
		lsp = {
			progress = { enabled = false },
			hover = { enabled = false },
			signature = { enabled = false },
			message = { enabled = false },
		},
	},
}
