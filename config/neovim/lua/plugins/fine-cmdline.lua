return {
	"VonHeikemen/fine-cmdline.nvim",
	dependencies = { "MunifTanjim/nui.nvim" },
	cmd = "FineCmdline",
	opts = {
		cmdline = { prompt = " CMD > " },
		popup = {
			position = { row = "12%", col = "50%" },
			size = { width = "60%" },
			border = { style = "single" },
			win_options = {
				winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder",
			},
		},
		hooks = {
			after_mount = function(input)
				vim.api.nvim_win_call(input.winid, function()
					vim.fn.matchadd("PhosphorMode", "^ CMD ")
				end)
			end,
		},
	},
}
