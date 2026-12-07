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

    settings.theme = {
      mode = "dark";
      source = "custom";
      custom_palette = "Noir";
    };
  };
}
