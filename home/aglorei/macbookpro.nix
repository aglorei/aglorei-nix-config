{outputs, ...}: {
  imports = [
    outputs.homeModules.dev
    ./global.nix
  ];

  home.username = "aglorei";
  home.homeDirectory = "/Users/aglorei";
  # Matches the existing deployment from aglorei-dotfiles; never change
  home.stateVersion = "25.05";
}
