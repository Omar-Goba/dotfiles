return {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-tree/nvim-web-devicons",
		"MunifTanjim/nui.nvim",
	},
	opts = {
		source_selector = {
			sources = {
				{ source = "filesystem", display_name = " Files " },
				{ source = "buffers", display_name = " Buffers " },
				{ source = "git_status", display_name = " Git " },
			},
		},
		default_component_configs = {
			indent = { expander_collapsed = ">", expander_expanded = "v" },
			icon = { folder_closed = ">", folder_open = "v", folder_empty = "-", folder_empty_open = "-" },
			modified = { symbol = "* " },
			git_status = {
				symbols = {
					added = "+", deleted = "-", modified = "~", renamed = "R",
					untracked = "?", ignored = ".", unstaged = "*", staged = "S", conflict = "!",
				},
			},
		},
	},
}
