-- Flip panes between side by side and one above the other.
--
-- If every split in the window runs the same way (a row or a column of
-- panes), the whole window flips and the panes keep their order, evenly
-- sized. Otherwise only the split holding the focused pane flips, when its
-- other side is a single pane.


local flipped = { horizontal = "vertical", vertical = "horizontal" }

local function active_window(view)
  for _, w in ipairs(view.windows or {}) do
    if w.window_id == view.active_window_id then return w end
  end
end

-- Blocks in layout order, and the one direction all splits share (or false).
local function leaves(node, out, dir)
  if node.block_id then
    out[#out + 1] = node.block_id
    return dir
  end
  local s = node.split
  if dir == nil then dir = s.direction elseif dir ~= s.direction then dir = false end
  dir = leaves(s.before, out, dir)
  return leaves(s.after, out, dir)
end

-- The split whose before or after is the block.
local function parent_of(node, id)
  local s = node.split
  if not s then return nil end
  if s.before.block_id == id or s.after.block_id == id then return s end
  return parent_of(s.before, id) or parent_of(s.after, id)
end

local function move(args)
  local r, e = rex.session.move_block(args)
  if r == nil then error(e, 0) end
end

local function flip()
  local view = rex.session.view{}
  local w = view and active_window(view)
  local layer = w and w.layers and w.layers[1]
  local root = layer and layer.layout
  if not root or root.block_id then return "nothing to flip" end
  local focused = w.focused_block_id

  local blocks = {}
  local dir = leaves(root, blocks, nil)
  if dir then
    local n = #blocks
    local ratio = root.split.ratio
    for i = 2, n do
      move{
        block_id = blocks[i], anchor_block_id = blocks[i - 1],
        direction = flipped[dir], side = "after",
        -- Even sizes; with two panes keep the split where it was.
        ratio = n == 2 and ratio or 1 / (n - i + 2),
      }
    end
  else
    local s = parent_of(root, focused)
    if not s then return "nothing to flip" end
    local other = s.before.block_id == focused and s.after or s.before
    if not other.block_id then return "the other side of this split has several panes" end
    move{
      block_id = other.block_id, anchor_block_id = focused,
      direction = flipped[s.direction],
      side = other == s.before and "before" or "after",
      ratio = s.ratio,
    }
  end
  if focused then rex.session.focus_block{ block_id = focused } end
end

rex.action{
  name     = "flip_layout",
  title    = "Flip Layout (Side by Side / Stacked)",
  category = "Panes",
  run      = function() return flip() end,
}
