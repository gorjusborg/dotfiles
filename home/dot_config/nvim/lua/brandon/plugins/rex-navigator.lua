return {
	"gorjusborg/rex-navigator.nvim",
	-- in a Rex pane
	cond = vim.env.REX_BLOCK ~= nil,
	-- load at startup: the plugin only creates its commands and mappings, and
	-- :checkhealth rex-navigator only finds loaded plugins
	lazy = false,
	-- copy the Rex half into ~/.config/rex on install and update
	build = ":RexNavigatorInstall",
}
