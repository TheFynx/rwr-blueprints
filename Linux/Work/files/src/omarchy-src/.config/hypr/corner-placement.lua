-- Place the focused tile at a corner or side of its workspace.
local function tiled_windows(ws)
  local result = {}
  for _, candidate in ipairs(hl.get_windows()) do
    if candidate.mapped and not candidate.hidden and not candidate.floating
        and candidate.workspace and candidate.workspace.id == ws.id then
      result[#result + 1] = candidate
    end
  end
  return result
end

local function ensure_dwindle(ws)
  if ws.tiled_layout ~= "dwindle" then
    hl.workspace_rule({ workspace = tostring(ws.id), layout = "dwindle" })
  end
end

local function with_dwindle_split(fn)
  local old_active = hl.get_config("dwindle.use_active_for_splits")
  local old_preserve = hl.get_config("dwindle.preserve_split")
  local ok, err = pcall(function()
    hl.config({ dwindle = { use_active_for_splits = true, preserve_split = true } })
    fn()
  end)
  hl.config({ dwindle = { use_active_for_splits = old_active, preserve_split = old_preserve } })
  return ok, err
end

local function focus_after_error(w)
  hl.dispatch(hl.dsp.window.float({ window = w, action = "unset" }))
  hl.dispatch(hl.dsp.focus({ window = w }))
end

-- Insert the focused tile at the requested corner of its workspace.
local function place_corner(horizontal, vertical)
  local w = hl.get_active_window()
  if not w or w.floating or not w.workspace or w.workspace.has_fullscreen then return end
  local ws = w.workspace
  if #tiled_windows(ws) < 2 then return end
  ensure_dwindle(ws)
  local windows = tiled_windows(ws)
  local left, top, right, bottom = math.huge, math.huge, -math.huge, -math.huge
  for _, candidate in ipairs(windows) do
    local p, s = candidate.at, candidate.size
    left, top = math.min(left, p.x), math.min(top, p.y)
    right, bottom = math.max(right, p.x + s.x), math.max(bottom, p.y + s.y)
  end
  local x = horizontal == "l" and left or right
  local y = vertical == "u" and top or bottom
  local target, best = nil, math.huge
  for _, candidate in ipairs(windows) do
    local p, s = candidate.at, candidate.size
    local dx = math.max(p.x - x, 0, x - p.x - s.x)
    local dy = math.max(p.y - y, 0, y - p.y - s.y)
    local distance = dx * dx + dy * dy
    if distance < best then target, best = candidate, distance end
  end
  -- Already occupies that corner: don't repeatedly subdivide the same area.
  if not target or target.address == w.address then return end
  local ok, err = with_dwindle_split(function()
    hl.dispatch(hl.dsp.window.float({ window = w, action = "set" }))
    -- Removing a full-height side can collapse the remaining column into
    -- a full-width vertical stack. Restore a side-by-side split first.
    if #windows > 2 and target.size.x > (right - left) * 0.9 then
      hl.dispatch(hl.dsp.focus({ window = target }))
      hl.dispatch(hl.dsp.layout("togglesplit"))
      best = math.huge
      for _, candidate in ipairs(tiled_windows(ws)) do
        local p, s = candidate.at, candidate.size
        local dx = math.max(p.x - x, 0, x - p.x - s.x)
        local dy = math.max(p.y - y, 0, y - p.y - s.y)
        local distance = dx * dx + dy * dy
        if distance < best then target, best = candidate, distance end
      end
    end
    hl.dispatch(hl.dsp.focus({ window = target }))
    hl.dispatch(hl.dsp.layout("preselect " .. vertical))
    hl.dispatch(hl.dsp.window.float({ window = w, action = "unset" }))
    hl.dispatch(hl.dsp.focus({ window = w }))
    hl.dispatch(hl.dsp.layout("splitratio 1.0 exact"))
  end)
  if not ok then
    focus_after_error(w)
    error(err)
  end
end

-- With two tiles, force a split on the requested side so the focused window
-- moves to that half. With three or more tiles, swap with the neighbour.
local function place_side(direction)
  local w = hl.get_active_window()
  if not w or w.floating or not w.workspace or w.workspace.has_fullscreen then return end
  local ws = w.workspace
  local windows = tiled_windows(ws)
  if #windows < 2 then return end
  if #windows > 2 then
    hl.dispatch(hl.dsp.window.swap({ direction = direction }))
    return
  end
  ensure_dwindle(ws)
  local other = windows[1].address == w.address and windows[2] or windows[1]
  local ok, err = with_dwindle_split(function()
    hl.dispatch(hl.dsp.window.float({ window = w, action = "set" }))
    hl.dispatch(hl.dsp.focus({ window = other }))
    hl.dispatch(hl.dsp.layout("preselect " .. direction))
    hl.dispatch(hl.dsp.window.float({ window = w, action = "unset" }))
    hl.dispatch(hl.dsp.focus({ window = w }))
    hl.dispatch(hl.dsp.layout("splitratio 1.0 exact"))
  end)
  if not ok then
    focus_after_error(w)
    error(err)
  end
end

return {
  corner = place_corner,
  side = place_side,
}
