<!-- markdownlint-disable MD013 -->
# 0011. Use en_DK for time and date formats

- **Status:** Accepted
- **Date:** 2026-12-06

## Context

I use 24-hour time. On Linux, time and date formatting come from the `LC_TIME` locale category, and the system locale is `en_US.UTF-8`, which is always 12-hour. No locale offers "US English, but 24-hour", so `LC_TIME` has to come from a different locale, and that locale also decides the date format and the first day of the week.

## Decision

Set `i18n.extraLocaleSettings.LC_TIME = "en_DK.UTF-8"` in [`modules/nixos/base.nix`](../../modules/nixos/base.nix), keeping `en_US.UTF-8` for everything else. `en_DK` gives 24-hour time, ISO 8601 dates (`2026-12-06`), weeks starting on Monday, and English month and day names.

Apps that format time themselves are configured to follow it where Nix can reach them:

- Zen: the `intl.regional_prefs.use_os_locales` preference is locked on by policy ([`modules/home/desktop/default.nix`](../../modules/home/desktop/default.nix)).
- Noctalia: its clock and shell time formats already default to `%H:%M`.

## Alternatives considered

- **`en_GB.UTF-8`:** 24-hour, but `DD/MM/YYYY` dates.
- **`C.UTF-8`:** 24-hour, but `MM/DD/YY` dates and Sunday week start.
- **Switching the whole system locale:** changes currency, paper size, and measurement units too, which I don't want.

## Consequences

- Some settings are stored outside Nix and must be set by hand once: the COSMIC panel clock's 24-hour toggle (COSMIC settings app, [ADR 0006](0006-cosmic-and-hyprland-noctalia-sessions.md)), and the time format in Slack and Zoom (stored with the account).
- Programs that read `LC_TIME` print ISO dates, so `date` and `ls -l` output look different from the Mac's.
