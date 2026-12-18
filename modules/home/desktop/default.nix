{inputs, ...}: {
  imports = [
    ./apps.nix
    ./hyprland.nix
    ./noctalia.nix
    ./theme.nix
    inputs.zen-browser.homeModules.beta
  ];

  # COSMIC's font setting only reaches libcosmic apps; Zen, GTK apps, and
  # Noctalia resolve fontconfig's generic families
  fonts.fontconfig.defaultFonts = {
    monospace = ["Mononoki Nerd Font Mono" "JuliaMono"];
    sansSerif = ["Mononoki Nerd Font Propo"];
  };

  # Launched as zen-beta; see docs/adr/0009-zen-browser-from-community-flake.md
  programs.zen-browser = {
    enable = true;
    # Writes ~/.config/mimeapps.list, which must not already exist unmanaged
    setAsDefaultBrowser = true;
    policies = {
      # Widevine, without a prompt, for Apple Music's web player (./apps.nix)
      EncryptedMediaExtensions.Enabled = true;
      ExtensionSettings."{30234fd2-2c93-48ff-8fe7-7ee72115a017}" = {
        installation_mode = "force_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/cosmic-noir-theme/latest.xpi";
      };
      Preferences = {
        # Default only, so it stays switchable in Settings
        "extensions.activeThemeID" = {
          Value = "{30234fd2-2c93-48ff-8fe7-7ee72115a017}";
          Status = "default";
        };
        # Dates and times follow LC_TIME (24-hour) instead of en-US
        "intl.regional_prefs.use_os_locales" = {
          Value = true;
          Status = "locked";
        };
      };
    };
  };

  # Quick Web Apps panics at startup unless it finds an app ID containing
  # "zen_browser" (the Flatpak's); the flake installs zen-beta.desktop instead
  xdg.desktopEntries.zen_browser = {
    name = "Zen Browser";
    exec = "zen-beta %U";
    icon = "zen-browser";
    noDisplay = true;
  };
}
