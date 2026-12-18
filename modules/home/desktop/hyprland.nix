# User half of the Hyprland session, written as plain Lua in ./hyprland/;
# see docs/adr/0016-hyprland-config-in-lua.md.
{
  lib,
  pkgs,
  ...
}: let
  # Lets the Lua files `require("palette")` instead of repeating hex values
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
