<!-- markdownlint-disable MD013 -->
# 0018. Suspend after 15 minutes idle, then hibernate after two hours

- **Status:** Accepted
- **Date:** 2026-12-14

## Context

The laptop's firmware offers only `s2idle` (`/sys/power/mem_sleep`), not S3. While suspended, RAM stays powered and the battery keeps draining, so a laptop left suspended in a bag can run flat.

Hibernation already works. The 72G swapfile lives inside LUKS ([ADR 0004](0004-encrypted-btrfs-disk-layout-with-disko.md)), so the RAM image is encrypted. The impermanence `wipe-root` service runs after hibernation resume ([ADR 0005](0005-root-impermanence.md)), so it never wipes a root that is about to be resumed. Nothing triggered hibernation automatically, though.

The settings were also inconsistent. Hyprland + Noctalia locked and turned the screens off, but never suspended. COSMIC suspends after 15 minutes ([ADR 0006](0006-cosmic-and-hyprland-noctalia-sessions.md)). The lid used logind's defaults (plain suspend).

## Decision

One policy for armin:

- **Idle, Hyprland session** ([`modules/home/desktop/noctalia.nix`](../../modules/home/desktop/noctalia.nix)): lock at 10 minutes, screens off at 11, and `systemctl suspend-then-hibernate` at 15. Idle inhibitors (video playback, Noctalia's caffeine toggle) hold all three back.
- **Idle, COSMIC session:** screen off at 10 minutes and suspend at 15, set by hand ([COSMIC parity guide](../guides/cosmic-parity.md)).
- **Lid** ([`hosts/armin/default.nix`](../../hosts/armin/default.nix)): `suspend-then-hibernate` on battery and on AC; ignored when docked with an external display.
- **Hibernate delay:** `HibernateDelaySec=2h`. A short break resumes instantly; anything longer stops draining.

Noctalia locks the session before any sleep through its "Lock before sleep" inhibitor, so every path resumes to the lock screen.

## Alternatives considered

- **Plain suspend everywhere:** fast to resume, but drains the battery until it is empty.
- **Hibernate immediately:** no drain, but every resume needs the LUKS passphrase and a slower boot.
- **Noctalia's native `suspend` action:** it does a plain suspend, so idle and the lid would behave differently. The behavior uses `action = "command"` instead.

## Consequences

- Hyprland idle and the lid behave the same, and neither can drain the battery for longer than two hours.
- COSMIC's idle suspend is a plain suspend and can't be configured to hibernate, so a COSMIC session left idle with the lid open is the one path that keeps draining.
- After two hours, resuming goes through the LUKS prompt and the hibernation image.
- If the swapfile is recreated, `resume_offset` must be updated ([install guide](../guides/install.md#enable-hibernation)), or every hibernation fails.
