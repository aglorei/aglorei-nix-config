<!-- markdownlint-disable MD013 -->
# 0020. Attach an installer and rescue ISO to each release

- **Status:** Accepted
- **Date:** 2026-12-17

## Context

Installing armin ([install guide](../guides/install.md)) starts from the stock NixOS graphical USB. It then fetches git and disko at whatever versions are current, and walks through seven manual steps. Repairing a system that won't boot follows the same path: boot any NixOS USB, then work out how to unlock LUKS and mount the btrfs subvolumes by hand.

[ADR 0019](0019-build-armin-in-ci-and-publish-from-workflow-run.md) already builds armin in CI and attaches files to each release from a `workflow_run` handoff. Any image published alongside would be capped at 2 GiB per release asset. armin's own closure is 21.8 GiB, so an image that installs offline can't be a release asset.

## Decision

**`nixosConfigurations.armin-installer`** ([`hosts/armin-installer/`](../../hosts/armin-installer/README.md)) is a minimal NixOS live image (about 1.5 GB) with flakes enabled, disko from this flake's lock, and an `install-armin` command. That command runs steps 3 to 7 of the install guide against a clone of this repository, checked out at the commit the ISO was built from. armin itself still comes from cache.nixos.org at install time.

[`build.yml`](../../.github/workflows/build.yml) builds the ISO in `nix-build-armin-installer` on every trigger, once `nix-flake-check` passes, so an update that breaks the installer fails before merge. Only pushes to `main` upload it as an artifact, kept for 7 days.

[`release.yml`](../../.github/workflows/release.yml) attaches it to the release whose tag points at the built commit, as `armin-installer-<version>-x86_64-linux.iso` with a `.sha256` next to it. It does this alongside the closure manifest, and the same idempotent check covers all three files.

## Alternatives considered

- **An offline image containing armin's whole closure:** about 8 to 10 GB compressed, over the asset cap, and it would need external hosting. cache.nixos.org already serves almost all of it.
- **Embedding the repository source in the image instead of cloning it:** this works offline, but installing needs the network for the binary cache anyway. A clone also leaves a real git checkout on the installed system.
- **Building the ISO only on pushes to `main`:** this saves a few minutes of runner time per pull request, but an installer broken by a Dependabot bump would only surface after merge.
- **Uploading the ISO from pull request runs too:** about 1.5 GB per run, and Dependabot rebases could keep tens of gigabytes stored. None of those copies would ever be published.

## Consequences

- Each release from this point carries an image that installs or repairs that release. Older releases have none.
- The image is unsigned, so Secure Boot must stay off to boot it, as with the stock ISO ([ADR 0008](0008-defer-secure-boot-and-tpm-unlock.md)).
- `install-armin` targets `/dev/nvme0n1`, as [`disko.nix`](../../hosts/armin/disko.nix) does. Testing it in a VM needs an emulated NVMe drive.
- The stock graphical USB stays documented as a fallback, and it offers a desktop and browser that the minimal image doesn't.
