return {
	"goolord/alpha-nvim",
	config = function()
		local dashboard = require("alpha.themes.dashboard")
		local eyes = ({ "•", "◕", "¬", "ᵔ" })[os.time() % 4 + 1]
		local banner = {
			[[      ✦      /\____/\           ·]],
			[[  ·      ⋆  /        \    ✧]],
			([[            ( %s  ᴥ %s )        ⋆]]):format(eyes, eyes),
			[[    ✧   ────oOO────OOo────  ·]],
			[[███╗   ██╗██╗   ██╗██╗███╗   ███╗]],
			[[████╗  ██║██║   ██║██║████╗ ████║]],
			[[██╔██╗ ██║██║   ██║██║██╔████╔██║]],
			[[██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║]],
			[[██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║]],
			[[╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝]],
		}
		local colors = { "#61e6d2", "#67cbff", "#809fff", "#ac8aff", "#e285e9", "#ff95b8" }
		local highlights = {}
		for i = 1, #banner - #colors do
			highlights[i] = { { "String", 0, -1 } }
		end
		for i, color in ipairs(colors) do
			local group = "AlphaLogo" .. i
			vim.api.nvim_set_hl(0, group, { fg = color })
			table.insert(highlights, { { group, 0, -1 } })
		end

		local function header()
			local height = vim.api.nvim_win_get_height(0)
			local compact = height < 17 or vim.api.nvim_win_get_width(0) < 36
			local art = compact and { [[=^..^=  nvim]] } or banner
			return {
				{ type = "padding", val = math.max(0, math.floor((height - #art - 5) / 2)) },
				{ type = "text", val = art, opts = { position = "center", hl = compact and "String" or highlights } },
				{ type = "padding", val = height < 8 and 0 or 2 },
			}
		end

		local function action(keys, label, command)
			local button = dashboard.button(keys, label, command)
			button.opts.width = 31
			button.opts.cursor = 0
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
				action("e", "  Empty buffer", "<cmd>enew<CR>"),
				{ type = "padding", val = 1 },
				action("SPC f f", "  Find files"),
			},
		})
	end,
}
