{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    ./hyprland.nix
    ./noctalia.nix
    inputs.zen-browser.homeModules.beta
  ];

  home.packages = [pkgs.wezterm];

  # Launched as zen-beta; see docs/adr/0009-zen-browser-from-community-flake.md
  programs.zen-browser = {
    enable = true;
    # Writes ~/.config/mimeapps.list, which must not already exist unmanaged
    setAsDefaultBrowser = true;
  };
}
