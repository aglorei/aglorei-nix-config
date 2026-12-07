{pkgs, ...}: {
  home.packages = [pkgs.tmux];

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
      font-family = "Mononoki Nerd Font Mono";
      # One step below Ghostty's default of 13; Ctrl+0 resets to this
      font-size = 12;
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
