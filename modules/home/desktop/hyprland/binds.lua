-- Keybinds mirror COSMIC's defaults (data/keybindings.ron in pop-os/cosmic-comp)
-- so muscle memory carries between the two sessions. New binds should follow
-- COSMIC where it has an equivalent action.

local mod = "SUPER"
local terminal = "ghostty"

local function bind(keys, dispatcher, flags)
  hl.bind(mod .. " + " .. keys, dispatcher, flags)
end

-- Each direction is reachable from both the vim keys and the arrows
local directions = {
  { keys = { "H", "left" }, direction = "left", workspace = "e-1" },
  { keys = { "J", "down" }, direction = "down", workspace = "e+1" },
  { keys = { "K", "up" }, direction = "up", workspace = "e-1" },
  { keys = { "L", "right" }, direction = "right", workspace = "e+1" },
}

for _, d in ipairs(directions) do
  for _, key in ipairs(d.keys) do
    bind(key, hl.dsp.focus({ direction = d.direction }))
    bind("SHIFT + " .. key, hl.dsp.window.move({ direction = d.direction }))
    bind("CTRL + " .. key, hl.dsp.focus({ workspace = d.workspace }))
    bind("SHIFT + CTRL + " .. key, hl.dsp.window.move({ workspace = d.workspace }))
  end
end

for i = 1, 9 do
  bind(tostring(i), hl.dsp.focus({ workspace = i }))
  bind("SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- Windows
bind("Q", hl.dsp.window.close())
hl.bind("ALT + F4", hl.dsp.window.close())
bind("M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
bind("F11", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
bind("G", hl.dsp.window.float({ action = "toggle" }))
bind("O", hl.dsp.layout("togglesplit"))
bind("mouse:272", hl.dsp.window.drag(), { mouse = true })
bind("mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Applications and session
bind("T", hl.dsp.exec_cmd("uwsm app -- " .. terminal))
bind("SHIFT + Escape", hl.dsp.exec_cmd("uwsm stop"))
