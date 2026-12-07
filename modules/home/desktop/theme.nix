# Noir desktop theming outside Noctalia; see docs/adr/0013-noir-theme.md.
{pkgs, ...}: let
  # Kanagawa icons recolored to the Noir palette, from atraxsrc's
  # cosmic-icon-themes release (GPL-3.0). Not in nixpkgs.
  cosmicNoirIcons = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "cosmic-noir-icon-theme";
    version = "1.6.0";
    src = pkgs.fetchurl {
      url = "https://github.com/atraxsrc/cosmic-icon-themes/releases/download/v${finalAttrs.version}/Cosmic-Noir-Dark.tar.xz";
      hash = "sha256-Y0cVJtEXwG+9sdI69Pk9RwFaVubLSXMRI7IBuy7d5Ss=";
    };
    sourceRoot = ".";
    # Icon caches are built by home-manager's profile, not per package
    dontFixup = true;
    installPhase = ''
      runHook preInstall
      mkdir --parents $out/share/icons
      cp --recursive Cosmic-Noir-Dark $out/share/icons/
      runHook postInstall
    '';
  });
in {
  # Sets the icon theme for GTK apps in the Hyprland session (settings.ini
  # and dconf). COSMIC picks its icons in its own Settings.
  gtk = {
    enable = true;
    iconTheme = {
      name = "Cosmic-Noir-Dark";
      package = cosmicNoirIcons;
    };
  };
}
