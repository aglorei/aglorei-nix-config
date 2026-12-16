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
    -- 10px everywhere: windows to the screen edges and to the bar (whose own
    -- margin in noctalia.nix is also 10px), and between windows (5px each)
    gaps_out = 10,
    gaps_in = 5,
    col = {
      -- As in COSMIC with Noir: a 1px accent hint on the focused window, and
      -- nothing drawn around the others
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
    -- A stack's tab bar in Noir: the focused tab is a filled accent block,
    -- the others raised containers. Locked groups use sage, like the resize
    -- mode border in binds.lua.
    groupbar = {
      -- Bold at a larger size: regular Mononoki is too thin to read at tab height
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
    -- Keyboard focus follows the pointer onto whichever window it is over, as
    -- in COSMIC with "Focus follows cursor" on. Hyprland's default, set here
    -- to record the choice.
    follow_mouse = 1,
    -- Mouse speed set in COSMIC (libinput acceleration speed, -1 to 1, with
    -- the default adaptive profile), so pointers move the same in both sessions
    sensitivity = -0.6,
    touchpad = {
      natural_scroll = true,
    },
  },
  cursor = {
    -- Keyboard focus changes leave the pointer where it is, as in COSMIC with
    -- "Cursor follows focus" off
    no_warps = true,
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

-- Frosted glass on Noctalia's bar, panels, and OSDs, as in COSMIC. Noctalia
-- asks for blur through ext-background-effect, which Hyprland doesn't
-- support, so its surfaces are blurred by namespace instead. ignore_alpha
-- keeps the blur off fully transparent edges such as rounded corners.
hl.layer_rule({
  match = { namespace = "^noctalia-(bar|panel|attached-panel|osd)" },
  blur = true,
  blur_popups = true,
  ignore_alpha = 0.3,
})

-- COSMIC's mouse speed doesn't apply to the touchpad, which keeps libinput's
-- default; input.sensitivity above would otherwise slow it down too
hl.device({
  name = "pixa3854:00-093a:1343-touchpad",
  sensitivity = 0,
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
