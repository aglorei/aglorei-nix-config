{outputs, ...}: {
  imports = [
    outputs.homeModules.dev
    outputs.homeModules.desktop
    ./global.nix
  ];

  # Username and home directory come from users.users.aglorei (NixOS module)
  home.stateVersion = "26.11";
}
