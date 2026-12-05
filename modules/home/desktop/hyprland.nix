# User half of the Hyprland session. Deliberately minimal: enough to log in,
# open a terminal, and move between workspaces. Grows in Phase 5.
{lib, ...}: {
  wayland.windowManager.hyprland = {
    enable = true;
    # Use the compositor and portal installed by modules/nixos/desktop/hyprland.nix
    package = null;
    portalPackage = null;
    # UWSM owns the systemd session; home-manager's integration would duplicate it
    systemd.enable = false;

    settings = {
      "$mod" = "SUPER";
      "$terminal" = "wezterm";

      # Let Hyprland pick resolution and scale for the internal panel
      monitor = [",preferred,auto,auto"];

      # Started here rather than as a systemd service so the bar only runs in
      # Hyprland, not in COSMIC (both sessions reach graphical-session.target).
      exec-once = ["uwsm app -- noctalia"];

      input.touchpad.natural_scroll = true;

      bind =
        [
          "$mod, Return, exec, uwsm app -- $terminal"
          "$mod, Q, killactive"
          "$mod, F, fullscreen"
          "$mod, V, togglefloating"
          "$mod SHIFT, E, exec, uwsm stop"
          "$mod, H, movefocus, l"
          "$mod, J, movefocus, d"
          "$mod, K, movefocus, u"
          "$mod, L, movefocus, r"
        ]
        ++ lib.concatMap (n: let
          ws = toString n;
        in [
          "$mod, ${ws}, workspace, ${ws}"
          "$mod SHIFT, ${ws}, movetoworkspace, ${ws}"
        ]) (lib.range 1 9);

      bindm = [
        "$mod, mouse:272, movewindow"
        "$mod, mouse:273, resizewindow"
      ];
    };
  };
}
