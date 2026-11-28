-- Rex config, migrated from ~/.tmux.conf (prefix ctrl+a)

-- send the prefix through to programs that use it
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- tabs and splits
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+a>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+a>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+a>'", "pane.split", { direction = "down" })

-- next/previous window (tab), like tmux
rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>p", "client.tab.previous")

-- prefix 0-9 jumps to a tab, tmux-style: 0 is the first tab. Rex counts
-- tabs from 1 by position, so there are never gaps (like renumber-windows on).
for n = 0, 9 do
  rex.bind("ctrl+a>" .. n, "client.tab.goto", { index = n + 1 })
end

-- sessions and remote hosts
rex.bind("ctrl+a>shift+s", "session.new.on_host")   -- new session on a host (prompts)
rex.bind("ctrl+a>s", "session.switch")              -- fuzzy-switch sessions, incl. remote
rex.bind("ctrl+a>shift+h", "client.host.switch")
rex.bind("ctrl+a>shift+0", "session.next")          -- prefix )
rex.bind("ctrl+a>shift+9", "session.previous")      -- prefix (
rex.bind("ctrl+a>shift+;", "client.palette.toggle") -- prefix :

-- hjkl pane traversal
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })

-- swap panes like tmux: prefix { swaps with the previous pane (swap-pane -U),
-- prefix } with the next (swap-pane -D). Focus stays on the pane you moved.
local function focused_block()
  local view = rex.session.view{}
  if not view then return nil end
  for _, w in ipairs(view.windows or {}) do
    if w.window_id == view.active_window_id then return w.focused_block_id end
  end
end

rex.action{
  name  = "swap_pane",
  title = "Swap Pane with Previous/Next",
  args  = { direction = "string" },
  run   = function(ctx, args)
    local me = focused_block()
    if not me then return end
    local step = args.direction == "next" and "focus_next_pane" or "focus_previous_pane"
    rex.session[step]{ wrap = true }
    local other = focused_block()
    if other and other ~= me then
      rex.session.swap_blocks{ block_id = me, other_block_id = other }
    end
    rex.session.focus_block{ block_id = me }
  end,
}
rex.bind("ctrl+a>shift+[", "swap_pane", { direction = "previous" })
rex.bind("ctrl+a>shift+]", "swap_pane", { direction = "next" })

-- allow closing splits like tmux
rex.bind("ctrl+a>x", "pane.close")

-- scrolling, like stock tmux: prefix [ enters copy mode (vi keys), and
-- prefix PageUp enters copy mode and scrolls up a page (tmux's copy-mode -u)
rex.bind("ctrl+a>[", "pane.copy_mode.enter")

rex.action{
  name  = "copy_mode_page_up",
  title = "Enter Copy Mode and Page Up",
  run   = function(ctx, args)
    rex.client.queue("pane.copy_mode.enter")
    rex.client.queue("pane.copy_mode.move", { to = "page_up" })
  end,
}
rex.bind("ctrl+a>pageup", "copy_mode_page_up")

-- rex-navigator.nvim: ctrl+h/j/k/l/\ move between Rex panes, or pass through
-- to vim/neovim/fzf so they can move between their own splits.
-- The use of pcall is to skip it if the plugin isn't installed.
local ok_nav, nav = pcall(require, "rex-navigator")
if ok_nav then nav.setup() end

-- prefix space flips panes between side by side and stacked (see flip_layout.lua)
require("flip_layout")
rex.bind("ctrl+a>space", "flip_layout")
