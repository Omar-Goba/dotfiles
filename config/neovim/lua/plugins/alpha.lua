return {
	"goolord/alpha-nvim",
	config = function()
		local dashboard = require("alpha.themes.dashboard")
		local eyes = ({ "•", "◕", "¬", "ᵔ" })[os.time() % 4 + 1]
		local banner = {
			[[       +          /\_/\          .]],
			([[  .          .-- ( %s.%s ) --.         +]]):format(eyes, eyes),
			[[         .-'     /  v  \    '-.]],
			[[    *   (___[o]___[o]___[o]___)   .]],
			[[           '---._______.---']],
			[[           /   /   |   \   \]],
			[[    ▄▄▄  ▄▄  ▄▄   ▄▄  ▄▄▄▄  ▄▄   ▄▄]],
			[[    ███▄ ██  ██   ██   ██   ███▄███]],
			[[    ██▀█▄██  ▀█▄ ▄█▀   ██   ██▀█▀██]],
			[[    ██ ▀███   ▀███▀   ▄██▄  ██   ██]],
			[[    ▀▀  ▀▀▀    ▀▀▀    ▀▀▀▀  ▀▀   ▀▀]],
		}
		local highlights = {}
		for i, group in ipairs({
			"PhosphorGlow", "PhosphorGlow", "PhosphorFade", "Title", "PhosphorFade", "Comment",
			"PhosphorGlow", "Title", "Title", "PhosphorFade", "Comment",
		}) do
			highlights[i] = { { group, 0, -1 } }
		end

		-- Chase the running lights, blink, then scan the logo into view.
		local function boot(frame)
			local art, colors = vim.deepcopy(banner), vim.deepcopy(highlights)
			local lamp = 0
			art[4] = art[4]:gsub("%[o%]", function()
				lamp = lamp + 1
				return lamp == frame % 3 + 1 and "[*]" or "[.]"
			end)
			if frame == 2 or frame == 3 then
				art[2] = art[2]:gsub("%( .- %)", "( -.- )")
			end
			if frame < 3 then art[6] = "" end
			for line = 7, #art do
				local scan = frame + 3
				if line > scan then
					art[line] = ""
				elseif line == scan then
					art[line] = art[line]:gsub("█", "#"):gsub("▄", "+"):gsub("▀", "-")
					colors[line] = { { "PhosphorGlow", 0, -1 } }
				end
			end
			return art, colors
		end

		local function header()
			local height = vim.api.nvim_win_get_height(0)
			local compact = height < 18 or vim.api.nvim_win_get_width(0) < 40
			local art, colors = banner, highlights
			local frame = vim.b.ufo_frame or 0
			if compact then
				art, colors = { [[=^..^=  nvim]] }, "Title"
			elseif frame < 9 then
				art, colors = boot(frame)
			end
			return {
				{ type = "padding", val = math.max(0, math.floor((height - #art - 5) / 2)) },
				{ type = "text", val = art, opts = { position = "center", hl = colors } },
				{ type = "padding", val = height < 8 and 0 or 2 },
			}
		end

		local function action(keys, label, command)
			local button = dashboard.button(keys, label, command)
			button.opts.width = 31
			button.opts.cursor = 0
			button.opts.hl_shortcut = "Title"
			return button
		end

		local alpha = require("alpha")
		local function replay()
			local buf = vim.api.nvim_get_current_buf()
			local run = (vim.b.ufo_run or 0) + 1
			vim.b.ufo_run = run
			local function draw(frame)
				if vim.api.nvim_get_current_buf() ~= buf or vim.b.ufo_run ~= run then return end
				vim.b.ufo_frame = frame
				alpha.redraw()
				if frame < 9 then vim.defer_fn(function() draw(frame + 1) end, 75) end
			end
			draw(0)
		end

		vim.api.nvim_create_autocmd("User", {
			pattern = "AlphaReady",
			callback = replay,
		})
		local function open_ufo()
			if vim.bo.filetype == "alpha" then return replay() end
			local previous = vim.api.nvim_get_current_buf()
			-- Keep self-wiping plugin buffers displayed in their original tab.
			local separate = vim.tbl_contains({ "wipe", "delete", "unload" }, vim.bo.bufhidden)
				or (not vim.o.hidden and vim.bo.modified)
			if separate then vim.cmd("tab split") end
			alpha.start(false)
			vim.keymap.set("n", "<Esc>", function()
				if separate then
					vim.cmd.close()
				elseif vim.api.nvim_buf_is_valid(previous) then
					vim.api.nvim_set_current_buf(previous)
				end
			end, { buffer = true, desc = "Return from UFO" })
		end
		vim.api.nvim_create_user_command("UFO", open_ufo, { desc = "Open or replay the UFO dashboard" })
		vim.keymap.set("n", "<leader>u", open_ufo, { desc = "Open or replay the UFO dashboard" })
		alpha.setup({
			opts = {
				setup = function()
					vim.opt_local.fillchars:append({ eob = " " })
					vim.keymap.set("n", "r", replay, { buffer = true, desc = "Replay UFO animation" })
					vim.keymap.set("n", "i", "<cmd>enew<CR>i", { buffer = true, desc = "Start typing" })
				end,
			},
			layout = {
				{ type = "group", val = header },
				action("e", "> EMPTY BUFFER", "<cmd>enew<CR>"),
				{ type = "padding", val = 1 },
				action("SPC f f", "> FIND FILES"),
			},
		})
	end,
}
