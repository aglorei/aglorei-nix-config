<!-- markdownlint-disable MD013 -->
# Architecture decision records

An ADR captures one decision: the situation that forced it, what was chosen, what was rejected, and what it costs. They answer "why is it like this?" months later.

| ADR | Decision | Status |
| --- | --- | --- |
| [0001](0001-record-architecture-decisions.md) | Record decisions as ADRs | Accepted |
| [0002](0002-nixos-as-linux-distribution.md) | NixOS as the Linux distribution | Accepted |
| [0003](0003-portable-dev-profile.md) | Portable dev profile shared with macOS | Accepted |
| [0004](0004-encrypted-btrfs-disk-layout-with-disko.md) | LUKS2 + btrfs subvolumes, declared with disko | Accepted |
| [0005](0005-root-impermanence.md) | Wipe the root filesystem on every boot | Accepted |
| [0006](0006-cosmic-and-hyprland-noctalia-sessions.md) | COSMIC and Hyprland + Noctalia side by side | Accepted |
| [0007](0007-kernel-and-hardware-support.md) | Newest kernel, nixos-hardware module, `xe` driver | Accepted |
| [0008](0008-defer-secure-boot-and-tpm-unlock.md) | Defer Secure Boot and TPM unlock | Accepted |
| [0009](0009-zen-browser-from-community-flake.md) | Zen as the default browser, from a community flake | Accepted |
| [0010](0010-remap-caps-lock-with-keyd.md) | Caps Lock as Escape, remapped with keyd | Accepted |
| [0011](0011-24-hour-time-with-en-dk-locale.md) | 24-hour time and ISO dates with `en_DK` | Accepted |
| [0012](0012-ghostty-as-terminal-emulator.md) | Ghostty as the terminal emulator | Accepted |
| [0013](0013-noir-theme.md) | Noir theme, vendored, with a red for errors | Accepted |
| [0014](0014-replace-fasd-with-zoxide.md) | zoxide instead of fasd; fzf through home-manager | Accepted |
| [0015](0015-portable-home-configuration.md) | Portable home configuration for machines that aren't mine | Accepted |
| [0016](0016-hyprland-config-in-lua.md) | Hyprland configuration in Lua, loaded through home-manager | Accepted |
| [0017](0017-release-please-and-dependabot-flake-updates.md) | Changelog from release-please, flake input updates from Dependabot | Accepted |
| [0018](0018-power-and-idle-policy.md) | Idle suspend at 15 minutes; lid and idle suspend then hibernate after 2h | Accepted |
| [0019](0019-build-armin-in-ci-and-publish-from-workflow-run.md) | Build armin in CI; publish release assets from a `workflow_run` handoff | Accepted |
| [0020](0020-installer-iso-per-release.md) | Attach an installer and rescue ISO to each release | Accepted |
| [0021](0021-copilot-release-summaries.md) | Summarize each release's package changes with Copilot | Accepted |
| [0022](0022-cache-terraform-in-ci-with-actions-cache.md) | Cache terraform's build output in CI with `actions/cache` | Superseded by 0023 |
| [0023](0023-replace-terraform-with-opentofu.md) | Replace terraform with OpenTofu | Accepted |

New ADRs copy [`template.md`](template.md) and take the next number. Accepted ADRs are not rewritten; a changed decision gets a new ADR marked "Supersedes NNNN", and the old one's status changes to "Superseded by NNNN".
