-- Monitors, input, colours, and autostart for the Hyprland session.

local noir = require("palette")

-- Desk layout: the external 4K monitor on the left, the laptop on its right,
-- centred vertically. Positions are in logical (scaled) pixels, so they are
-- derived from each panel's resolution and scale. The LG is matched by make
-- and model rather than its full description, which includes a serial.
local external = { width = 3840, height = 2160, scale = 1.25 }
local laptop = { width = 2880, height = 1920, scale = 5 / 3 }

-- Rounded: 5/3 is not exact in floating point, and positions must be integers
local function logical(px, scale)
  return math.floor(px / scale + 0.5)
end

local external_w = logical(external.width, external.scale)
local external_h = logical(external.height, external.scale)
local laptop_h = logical(laptop.height, laptop.scale)

hl.monitor({
  output = "desc:LG Electronics LG HDR 4K",
  mode = "preferred",
  position = "0x0",
  scale = external.scale,
})

hl.monitor({
  output = "eDP-1",
  mode = "preferred",
  position = external_w .. "x" .. (external_h - laptop_h) // 2,
  scale = laptop.scale,
})

-- Any other display: Hyprland picks resolution, placement, and scale
hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = "auto",
})

hl.config({
  general = {
    -- COSMIC's gaps as set in its Settings, (0, 4): windows flush with the
    -- screen edges and 4px apart. gaps_in pads each window, so 2px per side
    -- adds up to 4px between neighbours.
    gaps_out = 0,
    gaps_in = 2,
    col = {
      -- As in COSMIC with Noir: a 1px accent hint on the focused window, and
      -- nothing drawn around the others
      active_border = noir.orange,
      inactive_border = "rgba(00000000)",
    },
  },
  group = {
    col = {
      border_active = noir.orange,
      border_inactive = "rgba(00000000)",
    },
  },
  input = {
    touchpad = {
      natural_scroll = true,
    },
  },
  binds = {
    -- Focus moves through a group's tabs before leaving it, like a COSMIC stack
    movefocus_cycles_groupfirst = true,
  },
  xwayland = {
    -- Let XWayland apps (e.g. Zoom) render at native resolution instead of
    -- being upscaled and blurry on the fractionally scaled displays
    force_zero_scaling = true,
  },
})

-- Four-finger vertical swipe switches workspaces, as in COSMIC
hl.gesture({
  fingers = 4,
  direction = "vertical",
  action = "workspace",
})

-- Started here rather than as a systemd service so the bar only runs in
-- Hyprland, not in COSMIC (both sessions reach graphical-session.target).
hl.on("hyprland.start", function()
  hl.exec_cmd("uwsm app -- noctalia")
end)
