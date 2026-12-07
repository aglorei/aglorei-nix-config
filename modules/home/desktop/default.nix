{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    ./apps.nix
    ./hyprland.nix
    ./noctalia.nix
    inputs.zen-browser.homeModules.beta
  ];

  home.packages = [pkgs.wezterm];

  # COSMIC's font setting only reaches libcosmic apps; fontconfig's generic
  # families are what Zen, GTK apps, and Noctalia resolve
  fonts.fontconfig.defaultFonts = {
    monospace = ["Mononoki Nerd Font Mono"];
    sansSerif = ["Mononoki Nerd Font Propo"];
  };

  # Launched as zen-beta; see docs/adr/0009-zen-browser-from-community-flake.md
  programs.zen-browser = {
    enable = true;
    # Writes ~/.config/mimeapps.list, which must not already exist unmanaged
    setAsDefaultBrowser = true;
    policies = {
      # Install and enable Widevine without a prompt; Apple Music's web player
      # (see ./apps.nix) and other streaming sites need it
      EncryptedMediaExtensions.Enabled = true;
      Preferences = {
        # Format dates and times on web pages with LC_TIME (24-hour) rather
        # than the browser's en-US default
        "intl.regional_prefs.use_os_locales" = {
          Value = true;
          Status = "locked";
        };
      };
    };
  };
}
