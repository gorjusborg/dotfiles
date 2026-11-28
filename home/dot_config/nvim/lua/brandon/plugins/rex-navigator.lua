-- Loaded everywhere so it stays updated (and its build runs) wherever Lazy
-- updates. It owns the navigation keys everywhere except inside tmux, where
-- vim-tmux-navigator does (see tmux-navigator.lua). Outside Rex it only moves
-- between Neovim windows.
return {
	"gorjusborg/rex-navigator.nvim",
	-- load at startup: the plugin only creates its commands, and
	-- :checkhealth rex-navigator only finds loaded plugins
	lazy = false,
	-- copy the Rex half into ~/.config/rex on install and update
	build = ":RexNavigatorInstall",
	init = function()
		-- the keys below are mapped only where this plugin should own them
		vim.g.rex_navigator_no_mappings = 1
	end,
	keys = function()
		if require("brandon.utils.multiplexer").current() ~= "rex" then
			return {}
		end
		return {
			{ "<c-h>", "<cmd>RexNavigateLeft<cr>", desc = "Rex Navigate Left" },
			{ "<c-j>", "<cmd>RexNavigateDown<cr>", desc = "Rex Navigate Down" },
			{ "<c-k>", "<cmd>RexNavigateUp<cr>", desc = "Rex Navigate Up" },
			{ "<c-l>", "<cmd>RexNavigateRight<cr>", desc = "Rex Navigate Right" },
			{ "<c-\\>", "<cmd>RexNavigatePrevious<cr>", desc = "Rex Navigate Previous" },
		}
	end,
}
