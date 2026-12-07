# Steam needs system-level pieces (32-bit graphics libraries, controller udev
# rules), so it is a NixOS module rather than a home package. Separate from
# desktop/ so a future host can leave it out. Game data lives under
# ~/.local/share/Steam, which survives the root wipe with the rest of /home.
{
  programs.steam.enable = true;
}
