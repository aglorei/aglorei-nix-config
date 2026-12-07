{pkgs, ...}: {
  services.desktopManager.cosmic.enable = true;
  # Ghostty is the terminal in both sessions (docs/adr/0012-ghostty-as-terminal-emulator.md);
  # COSMIC's terminal shortcut is repointed by hand (docs/guides/cosmic-noir-theme.md)
  environment.cosmic.excludePackages = [pkgs.cosmic-term];
  # Login screen for both sessions
  services.displayManager.cosmic-greeter.enable = true;
}
