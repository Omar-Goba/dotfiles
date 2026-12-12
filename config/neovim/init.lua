local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

require("core.autocmds")
require("core.options")
require("core.keymaps")
vim.cmd.colorscheme("phosphor")
require("lazy").setup("plugins", {
	ui = {
		icons = {
			cmd = ":", config = "C", event = "!", favorite = "*", ft = "F",
			init = "I", import = "<", keys = "K", lazy = "z", plugin = "P",
			runtime = "R", require = "+", source = "@", start = ">",
		},
	},
})
