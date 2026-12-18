<!-- markdownlint-disable MD013 -->
# Wayland compositors and desktop shells

## What they are

On macOS, the window server, Dock, menu bar, and Spotlight are one product. On Linux they are separate, replaceable layers:

| Layer | Job | Examples |
| --- | --- | --- |
| **Wayland** | The *protocol* apps use to talk to the display server | (a spec, not a program) |
| **Compositor** | The display server: draws windows, handles input, manages monitors, decides window layout | Hyprland, niri, Mutter (GNOME), KWin (KDE), cosmic-comp |
| **Desktop shell** | The surrounding UI: panel/bar, launcher, notifications, lock screen, quick settings | Noctalia, waybar + fuzzel + mako, GNOME Shell |
| **Desktop environment** | Compositor + shell + settings app + core apps, built to work together | COSMIC, GNOME, KDE Plasma |
| **Display manager / greeter** | The login screen that starts a session | cosmic-greeter, GDM, SDDM |

A **tiling** compositor arranges windows automatically into non-overlapping tiles and is driven mostly from the keyboard. A **floating** compositor lets windows overlap, like macOS.

**Wayland** replaced the older **X11** system. Most apps now run natively on Wayland; older X11-only apps run through a compatibility layer called XWayland.

## How this repo uses them

Two complete sessions are installed side by side and picked at the cosmic-greeter login screen ([ADR 0006](../adr/0006-cosmic-and-hyprland-noctalia-sessions.md)):

- **COSMIC**: a full desktop environment from System76, written in Rust, with toggleable tiling. Configured mostly through its own Settings app. [`modules/nixos/desktop/cosmic.nix`](../../modules/nixos/desktop/cosmic.nix).
- **Hyprland + Noctalia**: Hyprland is a tiling compositor configured in Lua files under [`modules/home/desktop/hyprland/`](../../modules/home/desktop/hyprland), loaded by [`hyprland.nix`](../../modules/home/desktop/hyprland.nix) ([ADR 0016](../adr/0016-hyprland-config-in-lua.md)). Noctalia is the desktop shell drawn on top of it ([`noctalia.nix`](../../modules/home/desktop/noctalia.nix)). Hyprland is launched through **UWSM**, which wraps the session in systemd so user services start and stop with it.

Hyprland keys mirror COSMIC's defaults, so the same habits work in both sessions: `Super+T` terminal, `Super+Q` close, `Super+H/J/K/L` (or arrows) focus, `Super+Shift+H/J/K/L` move window, `Super+1..9` switch workspace, `Super+Shift+1..9` move window to workspace, `Super+Alt+H/J/K/L` focus monitor, `Super+Shift+Alt+H/J/K/L` move window to monitor, `Super+Ctrl+Alt+H/J/K/L` move workspace to monitor (Hyprland only), `Super` (tap) or `Super+/` launcher, `Super+Escape` lock, `Print` screenshot, `Alt+Tab` window switcher, `Super+S` stack, `Super+R` resize mode, `Super+Shift+Escape` log out. Shell actions such as the launcher, lock screen, screenshots, and volume go through Noctalia's command line (`noctalia msg`). The full list is in [`binds.lua`](../../modules/home/desktop/hyprland/binds.lua).

Noctalia reads `~/.config/noctalia/config.toml`, generated from `noctalia.nix`. Changes made in its own settings window (`noctalia msg settings-open`) are saved to `~/.local/state/noctalia/settings.toml` instead, and override the Nix values. That is handy for trying a setting out, but once it moves into `noctalia.nix`, delete it from the state file or it keeps shadowing the declared value. `noctalia config export` prints the merged result, and `noctalia config validate` warns about unknown keys.

Editing those Lua files on armin gets completion for Hyprland's `hl` API: the folder's `.luarc.json` points the Lua language server at the stubs shipped with the installed Hyprland.

## Further reading

- [Hyprland wiki](https://wiki.hypr.land/).
- [Noctalia docs](https://docs.noctalia.dev/).
- [COSMIC on the NixOS wiki](https://wiki.nixos.org/wiki/COSMIC).
- [Arch wiki: Wayland](https://wiki.archlinux.org/title/Wayland).
