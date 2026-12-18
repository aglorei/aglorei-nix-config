{pkgs, ...}: {
  services.desktopManager.cosmic.enable = true;
  # Ghostty replaces it (docs/adr/0012-ghostty-as-terminal-emulator.md)
  environment.cosmic.excludePackages = [pkgs.cosmic-term];
  # Applets are added to the panel by hand (docs/guides/cosmic-noir-theme.md)
  environment.systemPackages = [
    # CPU/GPU/NPU/memory applet (reads Intel xe, unlike minimon)
    pkgs.cosmic-ext-applet-sysinfo
    pkgs.cosmic-ext-applet-weather
    pkgs.cosmic-ext-calculator
    # Detailed forecast for the weather applet
    pkgs.forecast
    # Standalone windows for web-only services (modules/home/desktop/apps.nix)
    pkgs.quick-webapps
  ];
  services.displayManager.cosmic-greeter.enable = true;
}
