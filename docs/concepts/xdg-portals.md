<!-- markdownlint-disable MD013 -->
# XDG desktop portals

## What they are

On Wayland, apps can't read the screen or browse arbitrary files on their own; that is a security property. **XDG desktop portals** are D-Bus services that do these things on an app's behalf, with the user's consent: open/save dialogs, screen sharing, screenshots, opening links, and so on. An app talks to the generic `xdg-desktop-portal` service, which forwards each request to a **backend** supplied by the current desktop (for example, `xdg-desktop-portal-hyprland` for screen sharing under Hyprland).

macOS has a rough equivalent in its permission prompts for screen recording and file access.

## How this repo uses them

- Installing COSMIC and Hyprland pulls in their portal backends (`xdg-desktop-portal-cosmic`, `xdg-desktop-portal-hyprland`, plus a GTK backend for file pickers).
- Each backend ships a `<desktop>-portals.conf` file. `xdg-desktop-portal` picks the one matching the session's `XDG_CURRENT_DESKTOP`, so the two sessions don't fight over which backend to use. No custom `xdg.portal.config` is needed unless something misbehaves.

Screen sharing under Hyprland goes through `xdg-desktop-portal-hyprland`: when an app such as Zen asks to share, its picker offers a whole monitor, a single window, or a region, and PipeWire carries the video stream.

When screen sharing (browser video calls) or file pickers fail in one session:

```sh
echo "$XDG_CURRENT_DESKTOP"
systemctl --user status xdg-desktop-portal.service
journalctl --user --unit xdg-desktop-portal --boot
```

## Further reading

- [Flatpak docs: portals](https://docs.flatpak.org/en/latest/portals.html).
- [`portals.conf(5)`](https://flatpak.github.io/xdg-desktop-portal/docs/portals.conf.html): how backends are selected.
- [Arch wiki: XDG Desktop Portal](https://wiki.archlinux.org/title/XDG_Desktop_Portal).
