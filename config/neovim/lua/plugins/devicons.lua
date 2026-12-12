-- Keep file-type colours in Telescope and Neo-tree with one printable ASCII cell.
return {
	"nvim-tree/nvim-web-devicons",
	priority = 900,
	config = function()
		local icons = require("nvim-web-devicons")
		local symbols = {
			lua = "L", py = "P", js = "J", jsx = "J", ts = "T", tsx = "T",
			sh = "$", bash = "$", zsh = "$", vim = "V", md = "#", txt = "=",
			json = "{", yaml = ":", yml = ":", toml = ":", html = "<", css = "%",
			git = "+", [".gitignore"] = "+", dockerfile = "D", makefile = "M",
		}
		local function ascii(entries)
			local overrides = {}
			for key, entry in pairs(entries) do
				local symbol = symbols[key] or entry.name:match("[A-Za-z]") or "-"
				overrides[key] = vim.tbl_extend("force", entry, { icon = symbol })
			end
			return overrides
		end
		icons.setup({
			override_by_filename = ascii(icons.get_icons_by_filename()),
			override_by_extension = ascii(icons.get_icons_by_extension()),
			override_by_operating_system = ascii(icons.get_icons_by_operating_system()),
			override_by_desktop_environment = ascii(icons.get_icons_by_desktop_environment()),
			override_by_window_manager = ascii(icons.get_icons_by_window_manager()),
		})
		icons.set_default_icon("-", "#65a472", "71")
	end,
}
