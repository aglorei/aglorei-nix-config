# Both sessions are installed side by side and chosen at the login screen.
# See docs/adr/0006-cosmic-and-hyprland-noctalia-sessions.md.
{pkgs, ...}: {
  imports = [
    ./cosmic.nix
    ./hyprland.nix
  ];

  # D-Bus prompter used by pinentry-gnome3 (gpg); it links against gcr 3
  services.dbus.packages = [pkgs.gcr_3];
}
