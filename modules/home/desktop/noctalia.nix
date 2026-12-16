# Noctalia desktop shell (bar, launcher, notifications, lock screen) for the
# Hyprland session. Started by Hyprland's exec-once, not a systemd service.
# Settings: https://docs.noctalia.dev/noctalia/configuration/
let
  noir = import ../dev/theme/palette.nix;
in {
  programs.noctalia = {
    enable = true;

    # Noir from cosmic-noir-theme, written as a Noctalia palette; see
    # docs/adr/0013-noir-theme.md. The shell font follows fontconfig's
    # sans-serif default (Mononoki, set in ./default.nix).
    customPalettes.Noir = {
      version = 2;
      base = "Noir";
      dark = {
        primary = noir.orange;
        on_primary = noir.bg;
        secondary = noir.sage;
        on_secondary = noir.bg;
        tertiary = noir.khaki;
        on_tertiary = noir.bg;
        error = noir.red;
        on_error = noir.bg;
        surface = noir.bg;
        on_surface = noir.fg;
        on_surface_variant = noir.muted;
        surface_container = noir.soot;
        outline_variant = noir.lines;
        shadow = "#000000";
        hover = noir.slate;
        on_hover = noir.fg;
        # Mirrors ../dev/assets/ghostty/Noir
        terminal = {
          background = noir.bg;
          foreground = noir.fg;
          cursor = noir.orange;
          cursor_text = noir.bg;
          selection_bg = "#3A3B3A";
          selection_fg = noir.fg;
          normal = {
            black = noir.black;
            red = noir.red;
            green = noir.sage;
            yellow = noir.khaki;
            blue = noir.ember;
            magenta = noir.ember;
            cyan = "#7B837B";
            white = "#BCBFBC";
          };
          bright = {
            black = noir.lines;
            red = noir.ember;
            green = "#A3BC98";
            yellow = "#C9C6B2";
            blue = noir.ember;
            magenta = noir.amber;
            cyan = noir.greysage;
            white = "#DADEDD";
          };
        };
      };
    };

    # Keys are Noctalia 5.x's TOML names (`noctalia config export full`);
    # `noctalia config validate` warns on anything unknown. Settings changed in
    # Noctalia's own settings window are saved to
    # ~/.local/state/noctalia/settings.toml and override these.
    settings = {
      theme = {
        mode = "dark";
        source = "custom";
        custom_palette = "Noir";
      };

      # A thin floating bar modelled on SpitfireGG/hyprFlake: the control
      # centre, system stats, and media on the left, workspace pills in the
      # centre, and status, weather, date, and time on the right. Widgets show
      # icons and numbers rather than names. The launcher, wallpaper, clipboard, and session buttons are
      # dropped: Super opens the launcher, and the control centre has the
      # session menu.
      bar.default = {
        position = "top";
        thickness = 28;
        # 10px from the screen edges, matching Hyprland's gaps_out
        # (hyprland/settings.lua) so the gap above the bar equals the gap
        # below it, and its ends line up with the windows
        margin_edge = 10;
        margin_ends = 10;
        radius = 12;
        concave_edge_corners = false;
        shadow = false;
        # Translucent, so Hyprland's layer rule (hyprland/settings.lua) can
        # frost it like COSMIC's panel
        background_opacity = 0.85;
        # Related widgets share a capsule, and the wider bar spacing separates
        # one capsule from the next
        widget_spacing = 16;
        capsule_group = let
          capsule = id: members: {
            inherit id members;
            fill = "surface_container";
            padding = 10.0;
            radius = 8.0;
            widget_spacing = 10;
          };
        in [
          (capsule "now-playing" ["media" "visualizer"])
          (capsule "connectivity" ["network" "bluetooth"])
          (capsule "levels" ["volume" "brightness"])
          (capsule "system" ["battery" "cpu" "ram" "temp"])
          (capsule "time" ["notifications" "weather" "date" "clock"])
        ];
        start = [
          "control-center"
          "battery"
          "cpu"
          "ram"
          "temp"
          "media"
          "visualizer"
        ];
        center = ["workspaces"];
        end = [
          "tray"
          "network"
          "bluetooth"
          "volume"
          "brightness"
          "notifications"
          "weather"
          "date"
          "clock"
        ];
      };

      widget = {
        # A mouse (Lucide's rat, vendored with its license) instead of the
        # default glyph; Noctalia's Tabler font has no rodent. An SVG renders
        # sharply at fractional scales, and colorize tints it like the other
        # icons
        control-center = {
          type = "control-center";
          custom_image = "${./assets/icons/rat.svg}";
          custom_image_colorize = true;
        };
        media = {
          type = "media";
          max_length = 300.0;
          title_scroll = "on_hover";
          # Only take up space while something is playing
          hide_when_no_media = true;
        };
        # Noctalia's media widget has no built-in visualizer, so a wave sits
        # beside it
        visualizer = {
          type = "audio_visualizer";
          show_wave = true;
          show_when_idle = false;
          color_1 = noir.orange;
          color_2 = noir.amber;
        };
        # Unlabelled pills: the focused workspace is a long accent pill, the
        # others short dots
        workspaces = {
          type = "workspaces";
          show_labels = false;
          focused_color = noir.orange;
          occupied_color = noir.fg;
          empty_color = noir.lines;
        };
        # The SSID slides out on hover instead of always taking up space
        network = {
          type = "network";
          peek = true;
        };
        # Plain numbers: CPU as a percentage, RAM in GiB
        cpu = {
          type = "sysmon";
          stat = "cpu_usage";
          visualization = "none";
          label_show_units = true;
        };
        ram = {
          type = "sysmon";
          stat = "ram_used";
          visualization = "none";
          label_show_units = true;
        };
        # Icon and temperature only, without the condition's name
        weather = {
          type = "weather";
          show_condition = false;
          show_temperature = true;
        };
        # ISO 8601, like the rest of the system (ADR 0011)
        date = {
          type = "clock";
          format = "{:%F}";
        };
        clock = {
          type = "clock";
          format = "{:%H:%M:%S}";
        };
      };

      weather.unit = "imperial";

      # App grid, so Super+A reads more like COSMIC's app library
      shell.launcher.app_grid = true;

      # Translucent panels (solid | soft | glass), frosted by Hyprland like
      # COSMIC's applets and launcher; see the layer rule in
      # hyprland/settings.lua
      shell.transparency_mode = "glass";

      notification.position = "top_right";

      # Lock after 10 minutes, turn the screens off a minute later, and
      # suspend at 15 minutes (COSMIC's default). Suspend runs
      # suspend-then-hibernate, like closing the lid, because the firmware's
      # s2idle keeps draining; Noctalia's native `suspend` action would only
      # suspend. See docs/adr/0018-power-and-idle-policy.md. Timeouts are
      # seconds of idle time; Noctalia's default of 0 disables a behavior. A
      # behavior's name is only a label: without an `action`, Noctalia ignores
      # it ("needs an action"). Note the underscore in `screen_off`.
      idle = {
        # Nix sorts attribute names, so spell out the evaluation order
        behavior_order = [
          "lock"
          "screen-off"
          "suspend"
        ];
        behavior = {
          lock = {
            enabled = true;
            action = "lock";
            timeout = 600;
          };
          screen-off = {
            enabled = true;
            action = "screen_off";
            timeout = 660;
          };
          suspend = {
            enabled = true;
            action = "command";
            command = "systemctl suspend-then-hibernate";
            timeout = 900;
          };
        };
      };

      wallpaper = {
        directory = "${./assets/wallpapers}";
        default.path = "${./assets/wallpapers/noir-motoko-kusanagi.webp}";
      };

      # Weather location comes from IP geolocation, so no place name is
      # committed to this public repository
      location.auto_locate = true;
    };
  };

  # The COSMIC NixOS module installs nm-applet, whose autostart entry skips
  # only COSMIC, KDE, and GNOME, so it would land in the Hyprland tray beside
  # Noctalia's own network widget. A user entry with Hidden=true masks it.
  xdg.configFile."autostart/nm-applet.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Network
    Hidden=true
  '';
}
