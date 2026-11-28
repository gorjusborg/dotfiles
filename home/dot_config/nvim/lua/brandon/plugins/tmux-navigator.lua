-- Installed everywhere so it stays updated. It owns the navigation keys only
-- inside tmux; everywhere else rex-navigator.nvim does (see rex-navigator.lua).
return {
	"christoomey/vim-tmux-navigator",
	init = function()
		-- the keys below are mapped only where this plugin should own them
		vim.g.tmux_navigator_no_mappings = 1
	end,
	cmd = {
		"TmuxNavigateLeft",
		"TmuxNavigateDown",
		"TmuxNavigateUp",
		"TmuxNavigateRight",
		"TmuxNavigatePrevious",
		"TmuxNavigatorProcessList",
	},
	keys = function()
		if require("brandon.utils.multiplexer").current() ~= "tmux" then
			return {}
		end
		return {
			{ "<c-h>", "<cmd><C-U>TmuxNavigateLeft<cr>", desc = "Tmux Navigate Left" },
			{ "<c-j>", "<cmd><C-U>TmuxNavigateDown<cr>", desc = "Tmux Navigate Down" },
			{ "<c-k>", "<cmd><C-U>TmuxNavigateUp<cr>", desc = "Tmux Navigate Up" },
			{ "<c-l>", "<cmd><C-U>TmuxNavigateRight<cr>", desc = "Tmux Navigate Right" },
			{ "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>", desc = "Tmux Navigate Previous" },
		}
	end,
}
