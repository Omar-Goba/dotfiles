-- Make gq/gqq wrap text and comments in Python buffers.
vim.bo.formatexpr = ""
vim.bo.textwidth = 88

vim.api.nvim_create_autocmd("LspAttach", {
	buffer = 0,
	callback = function()
		vim.bo.formatexpr = ""
	end,
})

-- Leave Visual mode first so '< and '> describe this selection, even backwards.
vim.keymap.set("x", "<leader>is", "<Esc><Cmd>lua require('core.python_imports').sort()<CR>", {
	buffer = true,
	desc = "Sort Python imports longest first",
})
vim.b.undo_ftplugin = (vim.b.undo_ftplugin or "") .. " | silent! xunmap <buffer> <leader>is"
