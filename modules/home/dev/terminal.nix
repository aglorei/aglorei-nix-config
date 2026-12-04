{pkgs, ...}: {
  home.packages = [pkgs.tmux];

  home.file.".tmux.conf".source = ./assets/tmux/tmux.conf;

  # Config only; the WezTerm app is installed by modules/home/desktop on Linux
  # and outside Nix on macOS.
  xdg.configFile."wezterm/wezterm.lua".source = ./assets/wezterm/wezterm.lua;
}
