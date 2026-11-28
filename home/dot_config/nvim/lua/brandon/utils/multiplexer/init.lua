-- Which terminal multiplexer Neovim is running in, for picking which
-- navigator plugin owns ctrl+h/j/k/l and ctrl+\.
local M = {}

local function set(v) return v ~= nil and v ~= "" end

--- "tmux", "rex", or nil. tmux is checked first: REX_BLOCK is inherited by
--- everything started from a Rex pane, including tmux, so inside tmux it says
--- nothing about where Neovim's neighbouring panes are.
function M.current()
	if set(vim.env.TMUX) then return "tmux" end
	if set(vim.env.REX_BLOCK) then return "rex" end
	return nil
end

return M
