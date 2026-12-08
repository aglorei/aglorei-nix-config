{
  imports = [
    ./editor.nix
    ./git.nix
    ./monitor.nix
    ./packages.nix
    ./shell.nix
    ./terminal.nix
  ];

  home.sessionPath = ["$HOME/.local/bin"];

  programs.home-manager.enable = true;
}
