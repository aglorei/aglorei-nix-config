# User half of the Hyprland session. Deliberately minimal: enough to log in,
# open a terminal, and manage windows the way COSMIC does. Grows in Phase 5.
# The configuration itself is plain Lua in ./hyprland/; see
# docs/adr/0016-hyprland-config-in-lua.md.
{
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
      settings = ./hyprland/settings.lua;
    };
  };
}
