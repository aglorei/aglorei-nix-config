{outputs, ...}: {
  imports = [
    outputs.homeModules.desktop
    outputs.homeModules.dev
    ./global.nix
  ];

  # Username and home directory come from users.users.aglorei (NixOS module)
  home.stateVersion = "26.11";
}
