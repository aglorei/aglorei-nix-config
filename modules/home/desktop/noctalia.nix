# Settings: https://docs.noctalia.dev/noctalia/configuration/
let
  noir = import ../dev/theme/palette.nix;
in {
  programs.noctalia = {
    enable = true;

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

    # Keys are Noctalia 5.x's TOML names (`noctalia config export full`).
    # Changes made in Noctalia's settings window override these.
    settings = {
      theme = {
        mode = "dark";
        source = "custom";
        custom_palette = "Noir";
      };

      # Modelled on SpitfireGG/hyprFlake. No launcher or session buttons:
      # Super opens the launcher, and the control centre has the session menu.
      bar.default = {
        position = "top";
        thickness = 28;
        # Matches gaps_out in hyprland/settings.lua, so the bar lines up with windows
        margin_edge = 10;
        margin_ends = 10;
        radius = 12;
        concave_edge_corners = false;
        shadow = false;
        # No strip behind the widgets: each widget or group is its own pill
        background_opacity = 0.0;
        capsule = true;
        capsule_thickness = 1.0;
        # Frosted by the layer rule in hyprland/settings.lua; matches the
        # opacity in the capsule helper below
        capsule_opacity = 0.85;
        # Noctalia's own blur covers the whole bar, transparent or not
        compositor_blur = false;
        widget_spacing = 8;
        capsule_group = let
          capsule = id: members: {
            inherit id members;
            fill = "surface_container";
            opacity = 0.85;
            padding = 10.0;
            radius = 8.0;
            widget_spacing = 10;
          };
        in [
          (capsule "now-playing" ["media" "visualizer"])
          (capsule "connectivity" ["network" "bluetooth"])
          (capsule "levels" ["volume" "brightness"])
          (capsule "system" ["battery" "cpu" "ram" "temp"])
          (capsule "time" ["weather" "date" "clock"])
        ];
        # Groups apply only where a lane names them as "group:<id>"
        start = [
          "control-center"
          "group:system"
          "group:now-playing"
        ];
        center = [
          "workspaces"
          "notifications"
        ];
        end = [
          "tray"
          "group:connectivity"
          "group:levels"
          "group:time"
        ];
      };

      widget = {
        # Lucide's rat (vendored with its license); Noctalia's Tabler font
        # has no rodent
        control-center = {
          type = "control-center";
          custom_image = "${./assets/icons/rat.svg}";
          custom_image_colorize = true;
        };
        media = {
          type = "media";
          max_length = 300.0;
          title_scroll = "on_hover";
          hide_when_no_media = true;
        };
        # The media widget has no built-in visualizer
        visualizer = {
          type = "audio_visualizer";
          show_wave = true;
          show_when_idle = false;
          color_1 = noir.orange;
          color_2 = noir.amber;
        };
        workspaces = {
          type = "workspaces";
          show_labels = true;
          focused_color = noir.orange;
          occupied_color = noir.fg;
          empty_color = noir.lines;
        };
        network = {
          type = "network";
          peek = true;
        };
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
        weather = {
          type = "weather";
          show_condition = false;
          show_temperature = true;
        };
        # ISO 8601, like LC_TIME (docs/adr/0011-24-hour-time-with-en-dk-locale.md)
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

      # Closer to COSMIC's app library, which Super+A opens there
      shell.launcher.app_grid = true;

      # Frosted by the layer rule in hyprland/settings.lua
      shell.transparency_mode = "glass";

      notification.position = "top_right";

      # Suspend is a command because the native `suspend` action can't
      # hibernate; see docs/adr/0018-power-and-idle-policy.md. Behaviors
      # without an `action` are ignored, and `screen_off` takes an underscore.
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
        default.path = "${./assets/wallpapers/noir-abstract-isometric.webp}";
      };

      # Keeps a place name out of this public repository
      location.auto_locate = true;
    };
  };

  # COSMIC's module installs nm-applet, whose autostart entry would add it to
  # the Hyprland tray beside Noctalia's network widget
  xdg.configFile."autostart/nm-applet.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Network
    Hidden=true
  '';
}
