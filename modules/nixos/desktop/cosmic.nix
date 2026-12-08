{pkgs, ...}: {
  services.desktopManager.cosmic.enable = true;
  # Ghostty is the terminal in both sessions (docs/adr/0012-ghostty-as-terminal-emulator.md);
  # COSMIC's terminal shortcut is repointed by hand (docs/guides/cosmic-noir-theme.md)
  environment.cosmic.excludePackages = [pkgs.cosmic-term];
  # Community apps and applets from cosmic-utils. Applets are added to the
  # panel or dock by hand (docs/guides/cosmic-noir-theme.md).
  environment.systemPackages = [
    # CPU/GPU/NPU/memory applet (reads Intel xe, unlike minimon)
    pkgs.cosmic-ext-applet-sysinfo
    # Current conditions in the panel; Forecast has the detailed view
    pkgs.cosmic-ext-applet-weather
    pkgs.cosmic-ext-calculator
    # Detailed forecast for the weather applet
    pkgs.forecast
    # Standalone windows for web-only services (see modules/home/desktop/apps.nix)
    pkgs.quick-webapps
  ];
  # Login screen for both sessions
  services.displayManager.cosmic-greeter.enable = true;
}
