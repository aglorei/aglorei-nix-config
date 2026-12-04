# PLACEHOLDER until install. Replaced by the output of:
#   nixos-generate-config --no-filesystems --root /mnt --show-hardware-config
# (see docs/guides/install.md). Filesystems come from disko.nix, so the
# generated file contains no disk UUIDs and is safe to publish.
{
  config,
  lib,
  modulesPath,
  ...
}: {
  imports = [(modulesPath + "/installer/scan/not-detected.nix")];

  boot.initrd.availableKernelModules = ["xhci_pci" "thunderbolt" "nvme" "usb_storage" "sd_mod"];
  boot.kernelModules = ["kvm-intel"];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
