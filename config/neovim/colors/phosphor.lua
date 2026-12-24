-- The two columns are RGB and the nearest useful xterm-256 ink.
-- The base green and cursor come from Terminal.app's Homebrew profile.
vim.o.background = "dark"
vim.cmd("highlight clear")
vim.g.colors_name = "phosphor"

local black = { "#000000", 16 }
local panel = { "#061607", 232 }
local shade = { "#0c3017", 22 }
local rule = { "#20502c", 22 }
local muted = { "#65a472", 71 }
local leaf = { "#54cb58", 77 }
local green = { "#28fe14", 46 }
local cursor = { "#38fe27", 46 }
local mint = { "#acff91", 156 }
local cyan = { "#44eaff", 51 }
local violet = { "#b39aff", 141 }
local orchid = { "#ff69c9", 205 }
local ivory = { "#fff5df", 230 }
local amber = { "#ffcf66", 221 }
local red = { "#ff7468", 203 }

local function paint(groups, fg, bg, attrs)
	local style = attrs or {}
	if fg then
		style.fg, style.ctermfg = fg[1], fg[2]
	end
	if bg then
		style.bg, style.ctermbg = bg[1], bg[2]
	end
	for group in groups:gmatch("%S+") do
		vim.api.nvim_set_hl(0, group, style)
	end
end

-- Green identifiers sit between violet declarations, pink branches and amber exits.
paint("Normal NormalNC", green, black)
paint("Identifier @variable @variable.parameter @property @variable.member", green)
paint("Delimiter @punctuation Special", muted)
paint("Operator @operator @keyword.operator", ivory)
paint("Statement Keyword PreProc StorageClass @keyword @keyword.function @keyword.type @keyword.modifier", violet, nil, { bold = true })
paint("Conditional Repeat @keyword.conditional @keyword.repeat", orchid, nil, { bold = true })
paint("Exception @keyword.return @keyword.exception @keyword.coroutine", amber, nil, { bold = true })
paint("Include @keyword.import", cyan, nil, { bold = true })
paint("@module @module.builtin @lsp.type.namespace", mint, nil, { bold = true })
paint("Type @type @type.builtin @constructor", ivory)
paint("Function @function @function.method @function.builtin", cyan)
paint("String Character @string", { "#ffe390", 222 })
paint("Constant Number Float Boolean @constant", { "#ff9659", 209 })
paint("Comment @comment CopilotSuggestion LspInlayHint", muted)
paint("Underlined @markup.link", cyan, nil, { underline = true })
paint("Title Directory @markup.heading", green, nil, { bold = true })
paint("Todo IncSearch CurSearch", black, amber, { bold = true })

-- Glass, dividers and reverse-video controls.
paint("Cursor TermCursor", black, cursor)
paint("CursorLine CursorColumn ColorColumn", nil, panel)
paint("LineNr FoldColumn SignColumn", muted)
paint("CursorLineNr MatchParen", black, green, { bold = true })
paint("NonText EndOfBuffer Whitespace WinSeparator SpecialKey", rule)
paint("Folded StatusLineNC TabLine TabLineFill", muted, panel)
paint("NormalFloat Pmenu StatusLine", leaf, panel)
paint("FloatBorder FloatTitle PmenuThumb", green, panel)
paint("Visual PmenuSel TabLineSel WildMenu", black, green)
paint("Search", black, mint)
paint("QuickFixLine PmenuSbar TelescopeSelection", mint, shade)
paint("TelescopeMatching CmpItemAbbrMatch", amber, nil, { bold = true })
paint("TelescopePromptPrefix TelescopeSelectionCaret MoreMsg Question ModeMsg", green)
paint("TelescopeBorder TelescopePromptBorder TelescopeResultsBorder TelescopePreviewBorder", leaf)
paint("PhosphorYank", black, mint)
paint("LspReferenceText LspReferenceRead LspReferenceWrite", nil, shade)
paint("PhosphorGlow", mint)
paint("PhosphorFade", leaf)
paint("PhosphorMode", black, green, { bold = true })
paint("PhosphorInsert", black, cyan, { bold = true })
paint("PhosphorVisual", black, orchid, { bold = true })
paint("PhosphorCommand", black, amber, { bold = true })
paint("PhosphorReplace", black, red, { bold = true })
paint("PhosphorStatus", muted, black)
paint("PhosphorFile", green, black)

-- Keep warnings and errors distinct even on a green screen.
paint("Error ErrorMsg DiagnosticError Removed GitSignsDelete", red)
paint("WarningMsg DiagnosticWarn", amber)
paint("DiagnosticInfo Changed GitSignsChange", cyan)
paint("DiagnosticHint DiagnosticOk Added GitSignsAdd", green)
paint("DiffAdd", mint, shade)
paint("DiffChange", cyan, { "#00252a", 23 })
paint("DiffText", black, cyan)
paint("DiffDelete", red, { "#320c10", 52 })
for kind, ink in pairs({ Error = red, Warn = amber, Info = cyan, Hint = green }) do
	paint("DiagnosticUnderline" .. kind, nil, nil, { sp = ink[1], undercurl = true, cterm = { underline = true } })
end
