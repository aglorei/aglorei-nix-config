<!-- markdownlint-disable MD013 -->
# Concepts

Short primers on the technologies this repo relies on: what each one is, how this repo uses it, and where to read more. Each is meant to be read in a couple of minutes; the linked sources go deeper.

| Concept | One-line summary |
| --- | --- |
| [btrfs subvolumes](btrfs-subvolumes.md) | One filesystem, several independently mountable trees |
| [GitHub Actions `workflow_run`](github-actions-workflow-run.md) | Running a privileged workflow after an unprivileged one, safely |
| [GitHub Copilot CLI in Actions](copilot-cli-in-actions.md) | Running Copilot's agent non-interactively in a workflow, with limited tools |
| [Impermanence](impermanence.md) | Starting from an empty root on every boot |
| [keyd](keyd.md) | Key remapping below the compositor, for every session and the TTY |
| [LUKS](luks.md) | Full-disk encryption beneath the filesystem |
| [Nix binary caches](nix-binary-caches.md) | Downloading build outputs instead of compiling them, and what CI does when there's none |
| [Nix flakes and generations](nix-flakes-and-generations.md) | How this repo becomes a running system, and how rollback works |
| [NixOS ISO images](nixos-iso-images.md) | Building a bootable live or installer image from a NixOS configuration |
| [release-please](release-please.md) | Turning Conventional Commits into a changelog and version numbers |
| [Wayland compositors and desktop shells](wayland-compositors-and-desktop-shells.md) | What COSMIC, Hyprland, and Noctalia each are |
| [XDG desktop portals](xdg-portals.md) | How sandboxed apps get file pickers and screen sharing |
