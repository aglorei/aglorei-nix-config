{
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/nvme0n1";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            # Boot files (including future Secure Boot artifacts) readable by root only
            mountOptions = ["umask=0077"];
          };
        };

        luks = {
          size = "100%";
          content = {
            type = "luks";
            # Becomes /dev/mapper/cryptroot; referenced by impermanence and hibernation
            name = "cryptroot";
            # No passwordFile: disko prompts for the passphrase interactively at format time
            settings.allowDiscards = true;
            content = {
              type = "btrfs";
              extraArgs = ["--force"];
              subvolumes = let
                opts = ["compress=zstd" "noatime"];
              in {
                # Recreated empty on every boot by modules/nixos/impermanence.nix
                "@root" = {
                  mountpoint = "/";
                  mountOptions = opts;
                };
                "@nix" = {
                  mountpoint = "/nix";
                  mountOptions = opts;
                };
                "@persist" = {
                  mountpoint = "/persist";
                  mountOptions = opts;
                };
                "@log" = {
                  mountpoint = "/var/log";
                  mountOptions = opts;
                };
                "@home" = {
                  mountpoint = "/home";
                  mountOptions = opts;
                };
                # Sized above RAM (64GB) so a full hibernation image always fits
                "@swap" = {
                  mountpoint = "/.swapvol";
                  swap.swapfile.size = "72G";
                };
              };
            };
          };
        };
      };
    };
  };

  # Both must be mounted in the initrd: /persist holds the password hash and
  # machine-id that activation needs, and /var/log captures early boot logs.
  fileSystems."/persist".neededForBoot = true;
  fileSystems."/var/log".neededForBoot = true;
}
