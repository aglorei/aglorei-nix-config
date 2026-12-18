-- Monitors, input, colours, and autostart for the Hyprland session.

local noir = require("palette")

-- External 4K monitor on the left, laptop on its right, centred vertically.
-- The LG is matched by make and model; its full description includes a serial.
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
    -- Matches the bar's margin in noctalia.nix
    gaps_out = 10,
    gaps_in = 5,
    col = {
      -- As in COSMIC with Noir
      active_border = noir.orange,
      inactive_border = "rgba(00000000)",
    },
  },
  decoration = {
    -- COSMIC's default "Round" theme gives windows radius_s, 8 logical px
    rounding = 8,
    rounding_power = 2.0,
  },
  group = {
    col = {
      border_active = noir.orange,
      border_inactive = "rgba(00000000)",
    },
    -- Locked groups use sage, like the resize mode border in binds.lua
    groupbar = {
      -- Regular Mononoki is too thin to read at tab height
      font_family = "Mononoki",
      font_size = 13,
      font_weight_active = "bold",
      font_weight_inactive = "bold",
      height = 22,
      gradients = true,
      indicator_height = 0,
      rounding = 8,
      gradient_rounding = 8,
      col = {
        active = noir.orange,
        inactive = noir.slate,
        locked_active = noir.sage,
        locked_inactive = noir.slate,
      },
      text_color = noir.bg,
      text_color_inactive = noir.fg,
      text_color_locked_active = noir.bg,
      text_color_locked_inactive = noir.fg,
    },
  },
  input = {
    -- Hyprland's default, kept explicit to match COSMIC's "Focus follows cursor"
    follow_mouse = 1,
    -- Same mouse speed as set in COSMIC
    sensitivity = -0.6,
    touchpad = {
      natural_scroll = true,
    },
  },
  cursor = {
    -- As in COSMIC with "Cursor follows focus" off
    no_warps = true,
  },
  binds = {
    -- Like a COSMIC stack
    movefocus_cycles_groupfirst = true,
  },
  xwayland = {
    -- XWayland apps (e.g. Zoom) are blurry when upscaled to fractional scales
    force_zero_scaling = true,
  },
})

-- Noctalia's own blur request covers the whole bar even when it is
-- transparent (off in noctalia.nix), so its surfaces are blurred here instead
hl.layer_rule({
  match = { namespace = "^noctalia-(bar|panel|attached-panel|osd)" },
  blur = true,
  blur_popups = true,
  ignore_alpha = 0.3,
})

-- COSMIC's mouse speed doesn't apply to the touchpad
hl.device({
  name = "pixa3854:00-093a:1343-touchpad",
  sensitivity = 0,
})

-- As in COSMIC
hl.gesture({
  fingers = 4,
  direction = "vertical",
  action = "workspace",
})

-- Not a systemd service: both sessions reach graphical-session.target, and
-- the bar must not start in COSMIC
hl.on("hyprland.start", function()
  hl.exec_cmd("uwsm app -- noctalia")
end)
