# Everyday GUI apps. Services with no official Linux client run in Zen
# instead of a third-party wrapper:
#   - WhatsApp: https://web.whatsapp.com
#   - Apple Music: https://music.apple.com (needs DRM, enabled in
#     ./default.nix). Cider 2 (`pkgs.cider-2`) is the fallback if the web
#     player falls short; it is paid, closed source, and third-party.
# In COSMIC, Quick Web Apps (installed by modules/nixos/desktop/cosmic.nix)
# can give either one its own window and launcher entry.
{
  lib,
  pkgs,
  ...
}: let
  defaultsFor = app: types: lib.genAttrs types (_: [app]);
in {
  home.packages = [
    # Chat
    pkgs.discord
    pkgs.signal-desktop
    pkgs.slack
    pkgs.zoom-us

    # Office
    pkgs.hunspell
    pkgs.hunspellDicts.en_US
    pkgs.libreoffice

    # Fonts with the same metrics as Microsoft's (Arial/Times/Courier,
    # Calibri, Cambria), so Office documents keep their layout
    pkgs.caladea
    pkgs.carlito
    pkgs.liberation_ttf
  ];

  programs.mpv = {
    enable = true;
    config = {
      # VA-API decoding on the Intel GPU, falling back to software if unsupported
      hwdec = "auto-safe";
      vo = "gpu-next";
    };
  };

  # home-manager owns mimeapps.list (see docs/adr/0009-zen-browser-from-community-flake.md),
  # so default apps are declared here rather than chosen in a settings app.
  xdg.mimeApps.defaultApplications =
    defaultsFor "mpv.desktop" [
      "audio/flac"
      "audio/mp4"
      "audio/mpeg"
      "audio/ogg"
      "audio/x-wav"
      "video/mp4"
      "video/quicktime"
      "video/webm"
      "video/x-matroska"
      "video/x-msvideo"
    ]
    // defaultsFor "writer.desktop" [
      "application/msword"
      "application/rtf"
      "application/vnd.oasis.opendocument.text"
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
    ]
    // defaultsFor "calc.desktop" [
      "application/vnd.ms-excel"
      "application/vnd.oasis.opendocument.spreadsheet"
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      "text/csv"
    ]
    // defaultsFor "impress.desktop" [
      "application/vnd.ms-powerpoint"
      "application/vnd.oasis.opendocument.presentation"
      "application/vnd.openxmlformats-officedocument.presentationml.presentation"
    ];
}
