{
  lib,
  pkgs,
  ...
}: {
  home.packages = [
    pkgs.julia-mono
    pkgs.nerd-fonts.mononoki
    pkgs.tmux
  ];

  # Lets fonts installed through home.packages be discovered on Linux
  fonts.fontconfig.enable = lib.mkDefault pkgs.stdenv.hostPlatform.isLinux;

  home.file.".tmux.conf".source = ./assets/tmux/tmux.conf;

  programs.ghostty = {
    enable = true;
    # nixpkgs' ghostty builds only on Linux; macOS installs the app outside
    # Nix and takes only this config
    package =
      if pkgs.stdenv.hostPlatform.isLinux
      then pkgs.ghostty
      else null;
    settings = {
      theme = "Noir";
      # Mononoki lacks most symbols outside its Nerd Font icons (⏸ ⏵ ✳ ✔ ●);
      # without an explicit fallback Ghostty picks Noto Emoji or Unifont, which
      # render at the wrong size. JuliaMono covers them at a monospace width
      # close to Mononoki's, so it is tried before any system fallback.
      font-family = ["Mononoki Nerd Font Mono" "JuliaMono"];
      font-size = 11;
      background-opacity = 0.95;
      background-blur = 20;
      # No title bar anywhere: hidden on macOS, GTK header bar off on COSMIC
      # (window borders, shadow, and resize edges stay), none drawn by Hyprland
      macos-titlebar-style = "hidden";
      gtk-titlebar = false;
    };
  };

  # A plain file rather than programs.ghostty.themes, which only takes Nix
  # attrsets; vendored from cosmic-noir-theme (docs/adr/0013-noir-theme.md)
  xdg.configFile."ghostty/themes/Noir".source = ./assets/ghostty/Noir;
}
