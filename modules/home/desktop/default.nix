{pkgs, ...}: {
  imports = [
    ./hyprland.nix
    ./noctalia.nix
  ];

  home.packages = [pkgs.wezterm];

  programs.firefox.enable = true;
}
