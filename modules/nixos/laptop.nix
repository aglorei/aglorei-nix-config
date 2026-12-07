# Framework Laptop 13 Pro specifics on top of nixos-hardware's
# framework-intel-core-ultra-series3 module, which already enables fwupd,
# fprintd, the Framework EC tool, and the nvme.noacpi power fix.
{pkgs, ...}: {
  # nixos-hardware only bumps the kernel when the default is older than 6.17.
  # Framework's guide asks for the newest (non-LTS) kernel on Panther Lake.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  hardware.enableRedistributableFirmware = true;

  # Panther Lake's Xe3 graphics is only driven by `xe`; nixos-hardware's Intel
  # GPU module defaults to the older `i915`, which does not support it.
  hardware.intelgpu = {
    driver = "xe";
    vaapiDriver = "intel-media-driver";
  };
  hardware.graphics.enable = true;

  hardware.bluetooth.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  # Thunderbolt/USB4 device authorization
  services.hardware.bolt.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;
}
