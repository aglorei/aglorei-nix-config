<!-- markdownlint-disable MD013 -->
# Update firmware

Framework distributes BIOS and device firmware through [LVFS](https://fwupd.org/), the Linux Vendor Firmware Service, which `fwupd` talks to. `fwupd` is enabled by the nixos-hardware Framework module, and its state persists across root wipes (`/var/lib/fwupd` in [`persistence.nix`](../../hosts/armin/persistence.nix)). Framework recommends `fwupdmgr` over graphical updaters.

```sh
fwupdmgr refresh          # fetch the latest metadata from LVFS
fwupdmgr get-devices      # what fwupd can see and update
fwupdmgr get-updates      # what is available
fwupdmgr update           # apply; BIOS updates are staged and run on reboot
```

Before a BIOS update: plug in the charger and make sure there's nothing unsaved; the reboot is automatic.

The BIOS for this board is listed on LVFS as [Framework Laptop 13 Pro (Panther Lake) BIOS](https://fwupd.org/lvfs/devices/work.frame.Laptop.PTL.BIOS.firmware). If an update hasn't reached LVFS yet, Framework's [knowledge base](https://knowledgebase.frame.work/) has the alternative EFI-shell update procedure.

After a BIOS update, check that **Secure Boot** settings are where you expect; firmware updates can reset them.
