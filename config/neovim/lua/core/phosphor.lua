local api = vim.api
local group = api.nvim_create_augroup("Phosphor", { clear = true })
local function on(events, callback)
	api.nvim_create_autocmd(events, { group = group, callback = callback })
end

on("TextYankPost", function()
	vim.hl.on_yank({ higroup = "PhosphorYank", timeout = 135, priority = vim.hl.priorities.user + 1 })
end)

-- Debounce independently of 'updatetime' and discard replies after movement.
local generation = 0
on({
	"TextYankPost", "CursorMoved", "BufEnter", "WinEnter", "InsertLeave",
	"BufLeave", "WinLeave", "InsertEnter", "TextChanged", "LspAttach",
}, function(ev)
	if ev.buf ~= api.nvim_get_current_buf() then return end
	generation = generation + 1
	local current = generation
	if vim.w.phosphor_word then
		vim.fn.matchdelete(vim.w.phosphor_word)
		vim.w.phosphor_word = nil
	end
	if vim.bo.buftype ~= "" then return end
	vim.lsp.buf.clear_references()
	if ev.event == "BufLeave" or ev.event == "WinLeave" or ev.event == "InsertEnter" then return end

	vim.defer_fn(function()
		if current ~= generation or api.nvim_get_current_buf() ~= ev.buf or vim.fn.mode() ~= "n" then return end
		local char = vim.fn.strcharpart(vim.fn.getline("."):sub(vim.fn.col(".")), 0, 1)
		if vim.fn.match(char, [[\k]]) < 0 then return end
		local method = "textDocument/documentHighlight"
		local client = vim.lsp.get_clients({ bufnr = ev.buf, method = method })[1]
		if not client then
			local word = vim.fn.expand("<cword>")
			local pattern = [[\C\V\<]] .. vim.fn.escape(word, "\\") .. [[\>]]
			vim.w.phosphor_word = vim.fn.matchadd("LspReferenceText", pattern, -1)
			return
		end
		local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
		client:request(method, params, function(err, refs)
			if current == generation and not err and refs then
				vim.lsp.util.buf_highlight_references(ev.buf, refs, client.offset_encoding)
			end
		end, ev.buf)
	end, 300)
end)
