<!-- markdownlint-disable MD013 -->
# 0006. Install COSMIC and Hyprland + Noctalia side by side

- **Status:** Accepted
- **Date:** 2026-12-04

## Context

Two desktops were candidates (background in [Wayland compositors and desktop shells](../concepts/wayland-compositors-and-desktop-shells.md)):

- **COSMIC**: a complete desktop environment from System76 with optional tiling. Works on day one, but its settings are stored in many small files written by its settings app, which home-manager can't fully declare.
- **Hyprland + Noctalia**: a tiling compositor plus a separate desktop shell (bar, launcher, notifications, lock screen). Everything is declarable in Nix, but I have to assemble and tune it myself, and both move quickly.

On most distributions, picking one is a commitment. On NixOS, both can be installed and selected per login.

## Decision

Enable both ([`modules/nixos/desktop/`](../../modules/nixos/desktop/default.nix)), with COSMIC's greeter as the login screen for both sessions:

- COSMIC is the dependable fallback from the first boot.
- Hyprland runs under [UWSM](https://github.com/Vladimir-csp/uwsm) so it is a proper systemd session. Its configuration ([`modules/home/desktop/hyprland.nix`](../../modules/home/desktop/hyprland.nix)) starts minimal and grows incrementally.
- Noctalia comes from nixpkgs (5.x) via home-manager's `programs.noctalia`, and is started by Hyprland's `exec-once` rather than as a systemd service, so it doesn't also appear inside COSMIC.

After a few weeks of use, whichever loses can be removed in a later ADR.

## Alternatives considered

- **COSMIC only:** least effort, least declarative.
- **Hyprland + Noctalia only:** a broken compositor config on a new laptop would leave no graphical fallback.
- **GNOME or KDE Plasma:** mature, but neither was the experience I wanted to try; Plasma's declarative tooling is also partial.
- **Noctalia flake input instead of nixpkgs:** newer releases, but nixpkgs 26.11 already ships 5.x and avoids another input to update.

## Consequences

- Two sessions' worth of packages on disk.
- Both sessions share the user's systemd and D-Bus services, so per-session things (like the Noctalia bar) must be started by the session rather than globally.
- Each desktop ships its own XDG portal implementation; the portals select themselves based on the session's `XDG_CURRENT_DESKTOP` (see [XDG desktop portals](../concepts/xdg-portals.md)). If screen sharing or file pickers misbehave in one session, start there.
