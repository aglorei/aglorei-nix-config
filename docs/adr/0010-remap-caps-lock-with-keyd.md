<!-- markdownlint-disable MD013 -->
# 0010. Remap Caps Lock to Escape with keyd

- **Status:** Accepted
- **Date:** 2026-12-06

## Context

I always use Caps Lock as Escape. On `armin` that needs to hold everywhere a keyboard is used: both desktop sessions ([ADR 0006](0006-cosmic-and-hyprland-noctalia-sessions.md)), the login screen, and text consoles.

Each Wayland compositor applies its own XKB options. Hyprland reads `input.kb_options` from its config, which home-manager can declare. COSMIC keeps its keyboard settings in files its settings app writes, which home-manager can't fully declare. The NixOS option `services.xserver.xkb.options` is not read by both. Remapping per desktop would mean two settings, one of them outside Nix, and the TTY would still be unmapped.

## Decision

Remap below the compositors with [keyd](../concepts/keyd.md), in [`modules/nixos/base.nix`](../../modules/nixos/base.nix): `capslock = esc` for every keyboard (`ids = ["*"]`). Every session, the greeter, and the TTY see a plain Escape key; no compositor needs a keyboard option.

## Alternatives considered

- **Hyprland `kb_options` plus COSMIC's settings app:** two places to keep in sync, one undeclared, and no effect on the TTY.
- **`services.xserver.xkb.options = "caps:escape"` with `console.useXkbConfig`:** covers the TTY and some compositors, but not reliably both sessions.
- **interception-tools with the caps2esc plugin:** the same input-layer approach, but a pipeline of several programs instead of one daemon with a small config.
- **Tap for Escape, hold for Control (keyd `overload`):** considered and declined; plain Escape matches how the Mac is set up. It is a one-line change if wanted later.

## Consequences

- External keyboards are remapped too. A programmable keyboard that already sends Escape from Caps Lock is unaffected; one that relies on Caps Lock would need its own `ids` entry.
- The LUKS passphrase prompt in the initrd runs before keyd starts, so Caps Lock behaves normally there.
- The Mac is not managed here ([ADR 0003](0003-portable-dev-profile.md)); its remap stays in macOS's keyboard settings.
