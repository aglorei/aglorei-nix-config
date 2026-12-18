<!-- markdownlint-disable MD013 -->
# Match COSMIC to the Hyprland session

COSMIC's settings are made in its Settings app and stored in `~/.config/cosmic` and `~/.local/state/cosmic-comp`, not in this repo ([ADR 0006](../adr/0006-cosmic-and-hyprland-noctalia-sessions.md)). This guide sets them so COSMIC behaves like the Hyprland + Noctalia session ([`hyprland/`](../../modules/home/desktop/hyprland/), [`noctalia.nix`](../../modules/home/desktop/noctalia.nix)). Both live under `/home`, so they survive reboots; repeat this after a reinstall or a new user profile.

Apply the [Noir theme](cosmic-noir-theme.md) first. Keybinds need no changes: [`binds.lua`](../../modules/home/desktop/hyprland/binds.lua) mirrors COSMIC's defaults.

## 1. Displays

Under **Settings → Displays**:

- **Scale:** 125% for the LG monitor. For the laptop panel, turn on **Additional scale options** and pick 170%. Hyprland uses 5/3 (about 167%) instead, because it only accepts scales that divide the panel's resolution into whole logical pixels, and 170% doesn't.
- **Arrangement:** the LG on the left, the laptop on its right, centred vertically.

## 2. X11 apps

Under **Settings → Applications → Legacy applications**, set **Scaling of X11 window system applications** to **Optimize for applications**. This is COSMIC's counterpart of Hyprland's `xwayland.force_zero_scaling`: X11 apps such as Zoom render sharply instead of being upscaled.

## 3. Window management

Under **Settings → Desktop → Window management**:

Turn **Focus follows cursor** on; Hyprland focuses the window under the pointer (`input.follow_mouse = 1`). Leave **Cursor follows focus** off (the default); Hyprland doesn't move the pointer when focus changes from the keyboard (`cursor.no_warps = true`).

The maximize and minimize buttons stay; Hyprland windows have no title bars, but COSMIC's are useful.

## 4. Appearance

Under **Settings → Desktop → Appearance**:

- **Gaps around tiled windows:** 10, close to Hyprland's 10px outer and 5px inner gaps.
- **Frosted glass:** leave it on. In Hyprland, the Noctalia bar and panels are translucent and blurred by a layer rule in [`settings.lua`](../../modules/home/desktop/hyprland/settings.lua).

## 5. Wallpaper

Under **Settings → Desktop → Wallpaper**, choose the image Noctalia uses, [`noir-abstract-isometric.webp`](../../modules/home/desktop/assets/wallpapers/noir-abstract-isometric.webp), from your clone of this repo. Don't pick a file from `~/Downloads`, where it is easily deleted.

## 6. Panel

Under **Settings → Desktop → Panel → Configure panel applets**, lay the applets out like the Noctalia bar:

- **Start:** power, tiling, and the system monitor
- **Center:** Workspaces
- **End:** network, Bluetooth, sound, battery, notifications, status area, weather, and time

The panel keeps its full width and translucent background; a floating, solid panel like Noctalia's looks out of place in COSMIC.

The weather applet's units are under its own settings (click it); Noctalia uses imperial.

## 7. Dock

Under **Settings → Desktop → Dock**, turn the dock off. The Hyprland session has none.

## 8. Clock

Under **Settings → Time & language → Date & time**, in **Date & time format**, turn on **24-hour time**, **Seconds**, and **Date**. Noctalia shows the date and `HH:MM:SS`.

## 9. Power

Under **Settings → Power & battery**:

- **Turn off the screen after:** 10 minutes. Noctalia locks at 10 minutes and turns the screens off a minute later.
- **Automatic suspend when plugged in** and **on battery power:** 15 minutes. Noctalia also suspends at 15 minutes, but with suspend-then-hibernate, so it hibernates after two hours; COSMIC's idle suspend is a plain suspend and can't be changed. See [ADR 0018](../adr/0018-power-and-idle-policy.md).

COSMIC has no separate lock timeout. Check whether the session locks when the screen turns off; if it doesn't, lock by hand with `Super+Escape`.

## 10. Input

- **Mouse:** set the speed to about −0.6. Hyprland uses this value in `input.sensitivity` (COSMIC's slider position is stored as `speed` in `~/.config/cosmic/com.system76.CosmicComp/v1/input_default`). Hyprland keeps the touchpad at its default speed, as COSMIC does.
- **Touchpad:** turn on **Natural scrolling**, as in Hyprland.

## What doesn't carry over

- Noctalia's control centre (`Super+C` in Hyprland) and audio visualizer have no COSMIC equivalent; COSMIC spreads quick settings across its panel applets.
- COSMIC shows notifications at the top centre, not the top right, and has no setting for it.
- `Shift+Print` takes a full-screen screenshot in Hyprland; in COSMIC, `Print` opens the screenshot tool, which has a full-screen option.

## Verify

- `Super`, `Super+/`, `Super+A`, `Super+R`, `Super+S`, `Super+Tab`, and `Super+Shift` with a direction act as they do in Hyprland.
- Moving the pointer over another window focuses it, and moving focus with the keyboard leaves the pointer where it is.
- Zoom's text is as crisp as Ghostty's.
- `cat ~/.config/cosmic/com.system76.CosmicComp/v1/focus_follows_cursor` prints `true`.
- Settings survive a reboot.
