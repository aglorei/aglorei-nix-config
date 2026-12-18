# WhatsApp and Apple Music have no official Linux client, so they run in Zen
# rather than a third-party wrapper. Cider 2 (`pkgs.cider-2`, paid and closed
# source) is the fallback if Apple Music's web player falls short.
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
      hwdec = "auto-safe";
      vo = "gpu-next";
    };
  };

  # home-manager owns mimeapps.list, so a settings app can't change these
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
