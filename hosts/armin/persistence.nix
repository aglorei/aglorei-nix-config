{
  # Everything outside these paths (and outside /home, /nix, /var/log) is
  # erased on every boot. Add state here when something forgets itself across
  # reboots; see docs/guides/persisting-new-state.md.
  environment.persistence."/persist" = {
    hideMounts = true;
    directories = [
      # UID/GID allocations; losing these can reassign file ownership
      "/var/lib/nixos"
      "/var/lib/systemd/backlight"
      "/var/lib/systemd/coredump"
      "/var/lib/systemd/rfkill"
      "/var/lib/systemd/timers"
      # Saved Wi-Fi networks
      "/etc/NetworkManager/system-connections"
      "/var/lib/NetworkManager"
      "/var/lib/bluetooth"
      # Thunderbolt/USB4 device authorizations
      "/var/lib/boltd"
      "/var/lib/fprint"
      "/var/lib/fwupd"
      "/var/lib/cosmic-greeter"
      # Secure Boot keys (Phase 6, lanzaboote)
      "/var/lib/sbctl"
    ];
    files = [
      "/etc/machine-id"
    ];
  };
}
