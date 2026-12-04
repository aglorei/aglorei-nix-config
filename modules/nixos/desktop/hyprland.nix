# System half of the Hyprland session: the compositor package, its portal,
# and the session entry. User settings live in modules/home/desktop/hyprland.nix.
{
  programs.hyprland = {
    enable = true;
    # UWSM runs Hyprland as a proper systemd user session, so services tied to
    # graphical-session.target start and stop with it.
    withUWSM = true;
  };
}
