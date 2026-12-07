<!-- markdownlint-disable MD013 -->
# Apply the Noir theme in COSMIC

COSMIC's appearance is not managed by this repo ([ADR 0013](../adr/0013-noir-theme.md)); it is imported once in COSMIC Settings and stays in `~/.config/cosmic`, which survives reboots. The same goes for the terminal shortcut and dock applets below. Repeat this after a reinstall or a new user profile.

Everything else (Ghostty, Neovim, Noctalia, GTK icons, Zen) is themed by the configuration itself after a rebuild.

## 1. Import the theme

1. Download `Noir.zip` from the [cosmic-noir-theme releases](https://github.com/atraxsrc/cosmic-noir-theme/releases/latest).
2. In COSMIC, open **Settings → Desktop → Appearance**, choose **Dark**, then **Import**, and pick `Noir.zip` (COSMIC 1.12 or later; on older versions, pick `cosmic/Noir.ron` from the repository instead).

## 2. Restore the fonts

The import sets the theme's own fonts (Maple). Set them back under **Settings → Desktop → Appearance → Fonts**:

- **Interface:** Mononoki Nerd Font Propo
- **Monospace:** Mononoki Nerd Font Mono

## 3. Choose the icons

The rebuild already installs the Cosmic-Noir-Dark icon theme. Under **Settings → Desktop → Appearance → Icons**, choose **Cosmic-Noir-Dark**, then restart open apps.

## 4. Point the terminal shortcut at Ghostty

COSMIC Terminal is not installed ([ADR 0012](../adr/0012-ghostty-as-terminal-emulator.md)), so COSMIC's built-in terminal shortcut (`Super+T`) does nothing until it is replaced. In **Settings → Input Devices → Keyboard → Keyboard shortcuts → Custom shortcuts**, add a shortcut that runs `ghostty`, bound to `Super+T`, and accept replacing the existing binding.

## 5. Add the resource monitor to the dock

The rebuild installs the [Minimon](https://github.com/cosmic-utils/cosmic-ext-applet-minimon) applet (CPU, memory, network, disk, and GPU usage), but COSMIC's dock layout is not managed by this repo either. Under **Settings → Desktop → Dock → Configure dock applets**, choose **Add applet**, pick **Minimon**, and drag it where you want it. Click the applet to choose which metrics it shows.

## Verify

- The panel and windows are charcoal with an orange accent.
- `fc-match sans-serif` reports Mononoki Nerd Font Propo.
- `Super+T` opens Ghostty.
- The dock shows Minimon's usage readout.
