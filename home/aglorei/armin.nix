{outputs, ...}: {
  imports = [
    outputs.homeModules.dev
    outputs.homeModules.desktop
  ];

  # Username and home directory come from users.users.aglorei (NixOS module)
  home.stateVersion = "26.11";
}
