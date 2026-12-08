{
  inputs,
  outputs,
  ...
}: {
  imports = [
    inputs.disko.nixosModules.disko
    inputs.home-manager.nixosModules.home-manager
    inputs.impermanence.nixosModules.impermanence
    # Framework's documented module for the Laptop 13 Pro (Intel Core Ultra Series 3)
    inputs.nixos-hardware.nixosModules.framework-intel-core-ultra-series3

    outputs.nixosModules.base
    outputs.nixosModules.desktop
    outputs.nixosModules.gaming
    outputs.nixosModules.impermanence
    outputs.nixosModules.laptop

    ./disko.nix
    ./hardware-configuration.nix
    ./persistence.nix
  ];

  networking.hostName = "armin";

  # Hibernation: resume from the swapfile inside the encrypted btrfs volume.
  # resume_offset is the swapfile's physical location, so it changes only if
  # the swapfile is recreated; see docs/guides/install.md ("Enable hibernation").
  boot.resumeDevice = "/dev/mapper/cryptroot";
  boot.kernelParams = ["resume_offset=533760"];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = {inherit inputs outputs;};
    users.aglorei = import ../../home/aglorei/armin.nix;
  };

  # Set once at install; never change. See https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion
  system.stateVersion = "26.11";
}
