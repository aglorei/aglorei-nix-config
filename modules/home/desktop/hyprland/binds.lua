-- Keybinds mirror COSMIC's defaults (data/keybindings.ron in pop-os/cosmic-comp)
-- so muscle memory carries between the two sessions. New binds should follow
-- COSMIC where it has an equivalent action. Shell actions (launcher, lock,
-- screenshots, OSDs) go through Noctalia's IPC, `noctalia msg`.

local noir = require("palette")

local mod = "SUPER"
local terminal = "ghostty"

local function bind(keys, dispatcher, flags)
  hl.bind(mod .. " + " .. keys, dispatcher, flags)
end

local function noctalia(cmd)
  return hl.dsp.exec_cmd("noctalia msg " .. cmd)
end

local function app(cmd)
  return hl.dsp.exec_cmd("uwsm app -- " .. cmd)
end

-- Each direction is reachable from both the vim keys and the arrows
local directions = {
  { keys = { "H", "left" }, direction = "left", monitor = "l", workspace = "e-1" },
  { keys = { "J", "down" }, direction = "down", monitor = "d", workspace = "e+1" },
  { keys = { "K", "up" }, direction = "up", monitor = "u", workspace = "e-1" },
  { keys = { "L", "right" }, direction = "right", monitor = "r", workspace = "e+1" },
}

-- Hyprland has no dispatcher for "move window to the monitor on the left",
-- so send it to that monitor's active workspace
local function move_to_monitor(selector)
  return function()
    local target = hl.get_monitor(selector)
    if target and target.active_workspace then
      hl.dispatch(hl.dsp.window.move({ workspace = target.active_workspace.id }))
    end
  end
end

for _, d in ipairs(directions) do
  for _, key in ipairs(d.keys) do
    bind(key, hl.dsp.focus({ direction = d.direction }))
    -- Group-aware, as in COSMIC: moving onto a stack joins it, and moving
    -- past the edge of a stack leaves it
    bind("SHIFT + " .. key, hl.dsp.window.move({ direction = d.direction, group_aware = true }))
    bind("CTRL + " .. key, hl.dsp.focus({ workspace = d.workspace }))
    bind("SHIFT + CTRL + " .. key, hl.dsp.window.move({ workspace = d.workspace }))
    bind("ALT + " .. key, hl.dsp.focus({ monitor = d.monitor }))
    bind("SHIFT + ALT + " .. key, move_to_monitor(d.monitor))
  end
end

for i = 1, 9 do
  bind(tostring(i), hl.dsp.focus({ workspace = i }))
  bind("SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- COSMIC's "last workspace": the highest-numbered one on the focused monitor
local function last_workspace()
  local monitor = hl.get_active_monitor()
  local last
  for _, ws in ipairs(hl.get_workspaces()) do
    if not ws.special and ws.id and ws.id > 0 and ws.monitor and monitor
      and ws.monitor.name == monitor.name and (not last or ws.id > last) then
      last = ws.id
    end
  end
  return last
end

bind("0", function()
  local ws = last_workspace()
  if ws then
    hl.dispatch(hl.dsp.focus({ workspace = ws }))
  end
end)
bind("SHIFT + 0", function()
  local ws = last_workspace()
  if ws then
    hl.dispatch(hl.dsp.window.move({ workspace = ws }))
  end
end)

-- Windows
bind("Q", hl.dsp.window.close())
hl.bind("ALT + F4", hl.dsp.window.close())
bind("M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
bind("F11", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
bind("G", hl.dsp.window.float({ action = "toggle" }))
bind("O", hl.dsp.layout("togglesplit"))
-- Stacking: Super+S turns the focused window into a stack (a Hyprland group),
-- or dissolves the stack it is in. Add windows by moving them onto it with
-- Super+Shift and a direction. Focus moves through its tabs first (settings.lua).
bind("S", hl.dsp.group.toggle())
bind("mouse:272", hl.dsp.window.drag(), { mouse = true })
bind("mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Window switcher; held open while the modifier is down
hl.bind("ALT + Tab", noctalia("window-switcher hold all"))
hl.bind("ALT + SHIFT + Tab", noctalia("window-switcher hold all reverse"))
bind("Tab", noctalia("window-switcher hold workspace"))
bind("SHIFT + Tab", noctalia("window-switcher hold workspace reverse"))

-- Resize mode: Super+R grows, Super+Shift+R shrinks, with the direction keys.
-- Escape or Return leaves the mode.
local step = 40
local function resize_mode(name, sign)
  hl.define_submap(name, function()
    for _, d in ipairs(directions) do
      local dx = (d.direction == "left" and -1 or d.direction == "right" and 1 or 0) * step * sign
      local dy = (d.direction == "up" and -1 or d.direction == "down" and 1 or 0) * step * sign
      for _, key in ipairs(d.keys) do
        hl.bind(key, hl.dsp.window.resize({ x = dx, y = dy, relative = true }), { repeating = true })
      end
    end
    hl.bind("Escape", hl.dsp.submap("reset"))
    hl.bind("Return", hl.dsp.submap("reset"))
  end)
end

resize_mode("resize", 1)
resize_mode("shrink", -1)
bind("R", hl.dsp.submap("resize"))
bind("SHIFT + R", hl.dsp.submap("shrink"))

-- While a resize mode is active, the focused window's border turns from the
-- Noir accent (settings.lua) to sage, and Noctalia shows a popup on entry
local modes = {
  resize = { icon = "arrows-maximize", label = "Resize" },
  shrink = { icon = "arrows-minimize", label = "Shrink" },
}
hl.on("keybinds.submap", function(name)
  local m = modes[name]
  hl.config({ general = { col = { active_border = m and noir.sage or noir.orange } } })
  if m then
    hl.exec_cmd("noctalia msg osd-show " .. m.icon .. " '" .. m.label .. " mode (Esc to exit)'")
  end
end)

-- Launcher: tap Super, or Super+/. Noctalia has no app library, so Super+A
-- opens the launcher too, which is set to an app grid (noctalia.nix); see
-- issue #31.
hl.bind("SUPER + SUPER_L", noctalia("panel-toggle launcher"), { release = true })
bind("slash", noctalia("panel-toggle launcher"))
bind("A", noctalia("panel-toggle launcher"))

-- Control centre, otherwise opened from the mouse icon at the left of the
-- bar. COSMIC has no counterpart, so Super+C is a Hyprland-only bind.
bind("C", noctalia("panel-toggle control-center"))

-- Applications and session
bind("T", app(terminal))
bind("B", app("zen-beta"))
bind("F", app("cosmic-files"))
bind("Escape", noctalia("session lock"))
bind("SHIFT + Escape", hl.dsp.exec_cmd("uwsm stop"))
hl.bind("Print", noctalia("screenshot-region"))
hl.bind("SHIFT + Print", noctalia("screenshot-fullscreen"))

-- Media and brightness keys; locked so they also work on the lock screen
local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", noctalia("volume-up"), held)
hl.bind("XF86AudioLowerVolume", noctalia("volume-down"), held)
hl.bind("XF86AudioMute", noctalia("volume-mute"), { locked = true })
hl.bind("XF86AudioMicMute", noctalia("mic-mute"), { locked = true })
hl.bind("XF86MonBrightnessUp", noctalia("brightness-up"), held)
hl.bind("XF86MonBrightnessDown", noctalia("brightness-down"), held)
hl.bind("XF86AudioPlay", noctalia("media toggle"), { locked = true })
hl.bind("XF86AudioPause", noctalia("media toggle"), { locked = true })
hl.bind("XF86AudioNext", noctalia("media next"), { locked = true })
hl.bind("XF86AudioPrev", noctalia("media previous"), { locked = true })

-- Not mirrored:
--   Super+X (swap window mode) and Super+Y (toggle tiling for the workspace)
--   have no Hyprland equivalent; Super+Shift+H/J/K/L already swaps with a
--   neighbour, and Super+G floats a single window.
--   Super+W (workspace overview): Noctalia has no overview panel for
--   Hyprland; see issue #30.
--   Super+Alt+Escape (terminate the compositor) is left out on purpose.
