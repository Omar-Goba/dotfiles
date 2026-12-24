local M = {}
local api = vim.api

local function warn(message)
	vim.notify(message, vim.log.levels.WARN, { title = "Sort imports" })
end

function M.sort()
	if vim.bo.filetype ~= "python" then return end
	local first, last = vim.fn.line("'<"), vim.fn.line("'>")
	if first >= last or vim.fn.visualmode() == "\22" then
		return warn("Select multiple import lines with V")
	end
	if vim.fn.visualmode() == "v" then
		local before = vim.fn.getline(first):sub(1, vim.fn.col("'<") - 1)
		local after = vim.fn.getline(last):sub(vim.fn.col("'>") + 1)
		if before:find("%S") or after:find("%S") then
			return warn("Select whole import lines with V")
		end
	end
	local ok, parser = pcall(vim.treesitter.get_parser, 0, "python")
	if not ok or not parser then return warn("Install the Python Tree-sitter parser") end
	local root = parser:parse()[1]:root()
	local lines = api.nvim_buf_get_lines(0, first - 1, last, false)
	local output, group = {}, {}

	-- Blank lines delimit groups. Equal lengths keep their original order.
	local function flush()
		table.sort(group, function(a, b)
			if a.length == b.length then return a.start < b.start end
			return a.length > b.length
		end)
		for _, item in ipairs(group) do
			for i = item.start, item.stop do
				output[#output + 1] = lines[i]
			end
		end
		group = {}
	end

	local i = 1
	while i <= #lines do
		local indent = lines[i]:match("^%s*")
		if indent == lines[i] then
			flush()
			output[#output + 1] = lines[i]
			i = i + 1
		else
			local row = first + i - 2
			local node = root:named_descendant_for_range(row, #indent, row, #indent + 1)
			if not node or (node:type() ~= "import_statement" and node:type() ~= "import_from_statement") then
				return warn("Select only complete imports. Keep future imports and standalone comments outside.")
			end
			local start, col, finish, end_col = node:range()
			local stop = finish - first + 2
			local tail = lines[stop] and vim.trim(lines[stop]:sub(end_col + 1))
			if node:has_error() or start ~= row or col ~= #indent or not tail
				or (tail ~= "" and tail:sub(1, 1) ~= "#")
				or (group[1] and group[1].parent ~= node:parent():id()) then
				return warn("Select complete imports in the same block")
			end
			local length = 0
			for line in vim.treesitter.get_node_text(node, 0):gmatch("[^\n]+") do
				length = length + vim.fn.strchars(vim.trim(line))
			end
			group[#group + 1] = { start = i, stop = stop, length = length, parent = node:parent():id() }
			i = stop + 1
		end
	end
	flush()
	if not vim.deep_equal(lines, output) then
		api.nvim_buf_set_lines(0, first - 1, last, false, output)
	end
end

return M
