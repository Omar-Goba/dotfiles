require("core.phosphor")

-- uiua filetype
vim.filetype.add({ extension = { ua = "uiua" } })

vim.api.nvim_create_autocmd("BufWritePost", {
	pattern = "*.ua",
	callback = function(_)
		vim.cmd(([[
            silent! !uiua fmt %s
            mkview
            e
            loadview
        ]]):format(vim.fn.expand("<amatch>")))
	end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
	callback = function(event)
		local clients = vim.lsp.get_clients({ bufnr = event.buf, method = "textDocument/formatting" })
		if #clients > 0 then
			vim.lsp.buf.format({ bufnr = event.buf })
		end
	end,
})

-- Markdown folding function
local function markdown_level()
	local line = vim.fn.getline(vim.v.lnum)

	-- Check header levels
	for level = 1, 6 do
		if line:match("^" .. string.rep("#", level) .. " ") then
			return ">" .. level
		end
	end

	return "="
end

-- Set up markdown folding autocommands
vim.api.nvim_create_autocmd("BufEnter", {
	pattern = "*.md",
	callback = function()
		vim.wo.foldexpr = "v:lua.markdown_level()"
		vim.wo.foldmethod = "expr"
	end,
})

-- Make the function available globally so foldexpr can access it
_G.markdown_level = markdown_level
