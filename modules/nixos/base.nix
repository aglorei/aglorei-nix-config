{
  outputs,
  pkgs,
  ...
}: {
  nix = {
    settings = {
      experimental-features = ["nix-command" "flakes"];
      trusted-users = ["@wheel"];
      auto-optimise-store = true;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
    # Flakes only: the flake's nixpkgs is also exposed as <nixpkgs> and in the registry
    channel.enable = false;
  };

  nixpkgs = {
    overlays = [outputs.overlays.unstable-packages];
    config.allowUnfree = true;
  };

  boot.loader = {
    systemd-boot = {
      enable = true;
      # Bounded so the 1G ESP never fills with old kernels
      configurationLimit = 10;
    };
    efi.canTouchEfiVariables = true;
  };

  networking.networkmanager.enable = true;

  i18n.defaultLocale = "en_US.UTF-8";
  # Laptop travels; follow location instead of hardcoding a zone
  services.automatic-timezoned.enable = true;

  # Users are fully declarative: root is reset every boot (impermanence), so
  # passwords set with `passwd` would be lost anyway. The hash lives outside
  # the repo on the persistent subvolume.
  users.mutableUsers = false;
  users.users.aglorei = {
    isNormalUser = true;
    extraGroups = ["wheel" "networkmanager" "wireshark"];
    shell = pkgs.zsh;
    hashedPasswordFile = "/persist/secrets/aglorei.passwd";
  };

  programs.zsh.enable = true;
  programs.git.enable = true;

  # Packet capture needs a setcap'd dumpcap, which only a system module can provide
  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };

  # Lets prebuilt, non-Nix binaries (LazyVim's Mason LSPs, pip wheels, vendor
  # CLIs) find a dynamic linker. See docs/adr/0002-nixos-as-linux-distribution.md
  programs.nix-ld.enable = true;
}
