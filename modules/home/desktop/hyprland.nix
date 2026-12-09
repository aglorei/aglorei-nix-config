# User half of the Hyprland session: monitors, input, and keybinds that mirror
# COSMIC's, with shell actions handed to Noctalia (./noctalia.nix).
# The configuration itself is plain Lua in ./hyprland/; see
# docs/adr/0016-hyprland-config-in-lua.md.
{
  lib,
  pkgs,
  ...
}: let
  # The Noir palette (docs/adr/0013-noir-theme.md) as a Lua module, so the
  # Lua files can `require("palette")` instead of repeating hex values
  palette = pkgs.writeText "palette.lua" (
    "return " + lib.generators.toLua {} (import ../dev/theme/palette.nix) + "\n"
  );
in {
  wayland.windowManager.hyprland = {
    enable = true;
    # Use the compositor and portal installed by modules/nixos/desktop/hyprland.nix
    package = null;
    portalPackage = null;
    # UWSM owns the systemd session; home-manager's integration would duplicate it
    systemd.enable = false;

    # Explicit so the format doesn't depend on home.stateVersion
    configType = "lua";
    extraLuaFiles = {
      binds = ./hyprland/binds.lua;
      inherit palette;
      settings = ./hyprland/settings.lua;
    };
  };
}
