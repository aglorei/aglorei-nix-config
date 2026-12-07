# Root impermanence: replace the @root subvolume with an empty one on every
# boot, before it is mounted. Adapted from the btrfs example in
# https://github.com/nix-community/impermanence. See docs/concepts/impermanence.md.
{utils, ...}: let
  device = "/dev/mapper/cryptroot";
  deviceUnit = "${utils.escapeSystemdPath device}.device";
in {
  # Runs in the systemd initrd (the only initrd since NixOS 26.11)
  boot.initrd.systemd = {
    services.wipe-root = {
      description = "Replace btrfs root subvolume with an empty one";
      unitConfig.DefaultDependencies = false;
      serviceConfig.Type = "oneshot";
      wantedBy = ["initrd.target"];
      requires = [deviceUnit];
      after = [
        deviceUnit
        # Let hibernation resume first; wiping root under a resumed image would corrupt it
        "local-fs-pre.target"
      ];
      before = ["sysroot.mount"];

      script = ''
        mkdir /btrfs_tmp
        mount ${device} /btrfs_tmp
        trap 'umount /btrfs_tmp' EXIT

        # Keep the previous root for 30 days in case something worth saving was lost
        if [[ -e /btrfs_tmp/@root ]]; then
          mkdir --parents /btrfs_tmp/old_roots
          timestamp=$(date --date="@$(stat --format=%Y /btrfs_tmp/@root)" "+%Y-%m-%d_%H:%M:%S")
          mv /btrfs_tmp/@root "/btrfs_tmp/old_roots/$timestamp"
        fi

        for i in $(find /btrfs_tmp/old_roots/ -maxdepth 1 -mtime +30); do
          btrfs subvolume delete --recursive "$i"
        done

        btrfs subvolume create /btrfs_tmp/@root
      '';
    };
  };

  boot.tmp.useTmpfs = true;
}
