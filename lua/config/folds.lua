-- Fold levels = the best structural source available (LSP folding ranges, else
-- treesitter) plus the nesting depth of "{{{" / "}}}" marker regions.
--
-- LazyVim normally points 'foldexpr' at one source or the other; this replaces
-- that choice, so its own fold handling is disabled in lua/plugins/folds.lua.
local M = {}

local cache = {} ---@type table<integer, { tick: integer, depth: integer[] }>

-- Depth of marker regions for every line of `buf`, cached per changedtick.
local function depths(buf)
	local tick = vim.b[buf].changedtick
	local c = cache[buf]
	if c and c.tick == tick then
		return c.depth
	end

	local markers = vim.split(vim.wo.foldmarker, ",")
	local open, close = vim.pesc(markers[1]), vim.pesc(markers[2])

	local depth, out = 0, {}
	for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
		local _, opened = line:gsub(open, "")
		local _, closed = line:gsub(close, "")
		depth = depth + opened
		out[i] = depth -- the "}}}" line still belongs to the region
		depth = math.max(depth - closed, 0)
	end

	cache[buf] = { tick = tick, depth = out }
	return out
end

-- Structural fold level for the current line, as a "0" / "1" / ">2" string.
local function structural(buf)
	if #vim.lsp.get_clients({ bufnr = buf, method = "textDocument/foldingRange" }) > 0 then
		return vim.lsp.foldexpr()
	end
	local ok, level = pcall(vim.treesitter.foldexpr)
	return ok and level or "0"
end

function M.foldexpr()
	local lnum = vim.v.lnum
	local buf = vim.api.nvim_get_current_buf()

	local prefix, level = tostring(structural(buf)):match("^([<>]?)(%d+)$")
	prefix, level = prefix or "", tonumber(level) or 0

	local depth = depths(buf)
	local here, prev = depth[lnum] or 0, depth[lnum - 1] or 0
	if here > prev then
		prefix = ">" -- a marker opens on this line
	end

	return prefix .. tostring(level + here)
end

return M
