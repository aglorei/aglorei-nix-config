{inputs, ...}: {
  imports = [
    ./apps.nix
    ./hyprland.nix
    ./noctalia.nix
    ./theme.nix
    inputs.zen-browser.homeModules.beta
  ];

  # COSMIC's font setting only reaches libcosmic apps; fontconfig's generic
  # families are what Zen, GTK apps, and Noctalia resolve. JuliaMono (installed
  # in ../dev/terminal.nix) fills symbols Mononoki lacks, as it does in Ghostty.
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
      # Install and enable Widevine without a prompt; Apple Music's web player
      # (see ./apps.nix) and other streaming sites need it
      EncryptedMediaExtensions.Enabled = true;
      # Noir browser theme from cosmic-noir-theme (docs/adr/0013-noir-theme.md)
      ExtensionSettings."{30234fd2-2c93-48ff-8fe7-7ee72115a017}" = {
        installation_mode = "force_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/cosmic-noir-theme/latest.xpi";
      };
      Preferences = {
        # Select the Noir theme on a fresh profile; still switchable in Settings
        "extensions.activeThemeID" = {
          Value = "{30234fd2-2c93-48ff-8fe7-7ee72115a017}";
          Status = "default";
        };
        # Format dates and times on web pages with LC_TIME (24-hour) rather
        # than the browser's en-US default
        "intl.regional_prefs.use_os_locales" = {
          Value = true;
          Status = "locked";
        };
      };
    };
  };

  # Quick Web Apps (modules/nixos/desktop/cosmic.nix) recognises Zen only by
  # an app ID containing "zen_browser" (the Flatpak's); the flake installs
  # zen-beta.desktop, and with no browser found the app panics at startup.
  # Hidden, so the launcher still shows a single Zen.
  xdg.desktopEntries.zen_browser = {
    name = "Zen Browser";
    exec = "zen-beta %U";
    icon = "zen-browser";
    noDisplay = true;
  };
}
