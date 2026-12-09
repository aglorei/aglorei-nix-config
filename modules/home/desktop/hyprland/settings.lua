-- Monitors, input, and autostart for the Hyprland session.

-- Let Hyprland pick resolution and scale for the internal panel
hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = "auto",
})

hl.config({
  input = {
    touchpad = {
      natural_scroll = true,
    },
  },
})

-- Started here rather than as a systemd service so the bar only runs in
-- Hyprland, not in COSMIC (both sessions reach graphical-session.target).
hl.on("hyprland.start", function()
  hl.exec_cmd("uwsm app -- noctalia")
end)
