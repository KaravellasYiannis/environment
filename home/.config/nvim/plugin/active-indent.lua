local api = vim.api
local ns = api.nvim_create_namespace("active-indent")
local group = api.nvim_create_augroup("active-indent", { clear = true })
local previous_buf

local colors = { "DiagnosticError", "DiagnosticInfo", "DiagnosticHint", "DiagnosticOk", "DiagnosticWarn" }

local function refresh()
	local buf = api.nvim_get_current_buf()
	if previous_buf and previous_buf ~= buf and api.nvim_buf_is_valid(previous_buf) then
		api.nvim_buf_clear_namespace(previous_buf, ns, 0, -1)
	end
	previous_buf = buf
	api.nvim_buf_clear_namespace(buf, ns, 0, -1)
	if not vim.wo.list or vim.bo.buftype ~= "" then
		return
	end

	local row = vim.fn.line(".")
	local width = vim.fn.indent(row)
	local current = api.nvim_get_current_line()
	if width == 0 or not current:find("%S") then
		return
	end

	local leading = current:match("^[ \t]*")
	local shiftwidth = vim.fn.shiftwidth()
	local level = math.floor((width - 1) / shiftwidth)
	local highlight = colors[level % #colors + 1]
	local col = level * shiftwidth + 1
	if leading:sub(-1) == "\t" then
		col = vim.fn.virtcol({ row, #leading }, true)[1]
	end

	api.nvim__ns_set(ns, { wins = { api.nvim_get_current_win() } })
	local chars = vim.opt_local.listchars:get()

	local function draw(lnum)
		local line = vim.fn.getline(lnum)
		if vim.fn.indent(lnum) < col then
			return not line:find("%S")
		end

		local byte = vim.fn.virtcol2col(0, lnum, col)
		local char = line:sub(byte, byte)
		-- shortcut: handles tab and space listchars; add lead/leadmultispace if used.
		local glyph = char == "\t" and chars.tab or char == " " and chars.space
		if glyph and vim.fn.virtcol({ lnum, byte }, true)[1] == col then
			api.nvim_buf_set_extmark(buf, ns, lnum - 1, byte - 1, {
				virt_text = { { vim.fn.strcharpart(glyph, 0, 1), highlight } },
				virt_text_pos = "overlay",
				hl_mode = "combine",
			})
		end
		return true
	end

	for lnum = row, vim.fn.line("w0"), -1 do
		if not draw(lnum) then
			break
		end
	end
	for lnum = row + 1, vim.fn.line("w$") do
		if not draw(lnum) then
			break
		end
	end
end

local cooling_down, queued = false, false
local function refresh_on_move()
	if cooling_down then
		queued = true
		return
	end

	cooling_down = true
	refresh()
	vim.defer_fn(function()
		cooling_down = false
		if queued then
			queued = false
			refresh_on_move()
		end
	end, 80)
end

api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "WinScrolled" }, {
	group = group,
	callback = refresh_on_move,
})
api.nvim_create_autocmd({ "BufWinEnter", "WinEnter", "TextChanged", "TextChangedI" }, {
	group = group,
	callback = refresh,
})
api.nvim_create_autocmd("OptionSet", {
	group = group,
	pattern = { "list", "listchars", "shiftwidth", "tabstop", "vartabstop" },
	callback = refresh,
})
