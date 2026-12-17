{
  inputs,
  lib,
  modulesPath,
  outputs,
  pkgs,
  ...
}: let
  # The commit this image was built from; install-armin checks it out, so the
  # installed system matches the release the ISO came with.
  rev = outputs.rev or "main";
  shortRev = outputs.shortRev or "dirty";

  install-armin = pkgs.writeShellApplication {
    name = "install-armin";
    runtimeInputs = [
      inputs.disko.packages.${pkgs.stdenv.hostPlatform.system}.disko
      pkgs.git
      pkgs.mkpasswd
      pkgs.util-linux
    ];
    # Steps 3 to 7 of docs/guides/install.md
    text = ''
      if [ "$(id --user)" -ne 0 ]; then
        echo "Run as root: sudo install-armin" >&2
        exit 1
      fi

      repo=/tmp/aglorei-nix-config
      if [ ! -d "$repo" ]; then
        git clone https://github.com/aglorei/aglorei-nix-config.git "$repo"
        git -C "$repo" checkout --detach ${rev}
      fi

      lsblk
      echo
      echo "Next: erase /dev/nvme0n1 and create the encrypted layout."
      echo "disko asks for confirmation, then for the LUKS passphrase."
      disko --mode destroy,format,mount "$repo/hosts/armin/disko.nix"

      nixos-generate-config --no-filesystems --root /mnt --show-hardware-config \
        > "$repo/hosts/armin/hardware-configuration.nix"

      echo "Login password for aglorei:"
      mkdir --parents /mnt/persist/secrets
      (umask 077 && mkpasswd --method=yescrypt > /mnt/persist/secrets/aglorei.passwd)
      if [[ "$(cat /mnt/persist/secrets/aglorei.passwd)" != \$y\$* ]]; then
        echo "Password hash is missing or malformed; nobody could log in." >&2
        exit 1
      fi

      nixos-install --flake "$repo#armin" --no-root-passwd

      dest=/mnt/home/aglorei/github.com/aglorei
      mkdir --parents "$dest"
      cp --recursive "$repo" "$dest/"
      chown --recursive 1000:100 /mnt/home/aglorei

      echo "Installed. Remove the USB and reboot."
    '';
  };
in {
  imports = [
    (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix")
  ];

  # Named after the commit; release.yml renames it to
  # armin-installer-<version>-x86_64-linux.iso on release
  image.baseName = lib.mkForce "armin-installer-${shortRev}-x86_64-linux";

  networking.hostName = "armin-installer";

  nix.settings.experimental-features = [
    "flakes"
    "nix-command"
  ];

  # git, cryptsetup, and btrfs-progs are already on the minimal installer
  environment.systemPackages = [
    install-armin
    inputs.disko.packages.${pkgs.stdenv.hostPlatform.system}.disko
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
}
