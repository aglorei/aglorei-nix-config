{
  imports = [
    ./packages.nix
    ./shell.nix
    ./git.nix
    ./editor.nix
    ./terminal.nix
  ];

  home.sessionPath = ["$HOME/.local/bin"];

  programs.home-manager.enable = true;
}
