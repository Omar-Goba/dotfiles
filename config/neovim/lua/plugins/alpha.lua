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

		local function header()
			local height = vim.api.nvim_win_get_height(0)
			local compact = height < 18 or vim.api.nvim_win_get_width(0) < 40
			local art = compact and { [[=^..^=  nvim]] } or banner
			return {
				{ type = "padding", val = math.max(0, math.floor((height - #art - 5) / 2)) },
				{ type = "text", val = art, opts = { position = "center", hl = compact and "Title" or highlights } },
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

		require("alpha").setup({
			opts = {
				setup = function()
					vim.opt_local.fillchars:append({ eob = " " })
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
