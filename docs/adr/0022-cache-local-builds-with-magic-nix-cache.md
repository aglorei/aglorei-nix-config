<!-- markdownlint-disable MD013 -->
# 0022. Cache armin's locally built paths in CI with Magic Nix Cache

- **Status:** Accepted
- **Date:** 2026-12-19

## Context

`nix-build-armin` ([ADR 0019](0019-build-armin-in-ci-and-publish-from-workflow-run.md)) averaged 9m44s. In run 50386554987, most of that was one package (#84):

| Phase | Duration |
| --- | --- |
| Evaluate armin | ~0.5 min |
| Substitute 2,541 paths (5.6 GiB) from cache.nixos.org | ~2.7 min |
| Build terraform go-modules | ~1 min |
| Build terraform | ~4.7 min |
| 266 other derivations (units, configs, wrappers) | seconds |

Terraform is BSL-licensed, so Hydra doesn't build it and cache.nixos.org has no binary. It comes from `pkgs.terraform` in [`modules/home/dev/packages.nix`](../../modules/home/dev/packages.nix), and its store path only changes when nixpkgs does, so most runs rebuild an identical output. Substitution itself is fast and too large to be worth caching (the Actions cache holds 10 GB per repository). `build.yml` must stay `permissions: contents: read`.

## Decision

**`nix-build-armin` runs `DeterminateSystems/magic-nix-cache-action`** right after the Nix installer, in [`build.yml`](../../.github/workflows/build.yml), with `use-flakehub: false` and `use-gha-cache: true`. It uploads only locally built paths to the repository's GitHub Actions cache and serves them as a substituter in later runs, so terraform, and any future unfree or overlaid package, is built once per nixpkgs revision and cache scope. FlakeHub Cache is turned off explicitly: it would need `id-token: write` and a FlakeHub account, while the Actions cache works with the read-only token.

**`nix-build-armin-installer` has no cache step.** It builds the ~1.5 GB squashfs and ISO locally, which would fill much of the 10 GB cap and evict terraform for paths that change whenever the configuration does.

## Alternatives considered

- **`actions/cache` with `nix copy` to a `file://` store,** keyed on `.#nixosConfigurations.armin.pkgs.terraform.outPath`: only `actions/` code and no downloaded daemon, but wired per package and about five steps of YAML. It's the fallback if Magic Nix Cache proves unreliable (open upstream issues report occasional 405 upload errors and daemon download timeouts).
- **Caching the whole store (for example `nix-community/cache-nix-action`):** cache.nixos.org already serves 5.6 GiB in under three minutes, and a full store wouldn't fit comfortably in 10 GB.
- **Cachix or another external binary cache:** needs a signing key secret. It would also spare the laptop and macOS from compiling terraform, which may be worth revisiting.
- **Replacing terraform with OpenTofu, or skipping its tests with `doCheck = false`:** changes tooling or drops upstream checks; a separate decision.

## Consequences

- A run on an unchanged `flake.lock` substitutes terraform, and `nix-build-armin` should take about four minutes.
- After a nixpkgs bump, terraform still compiles once in the pull request and once more on `main`, because a pull request's cache entries are visible only to that pull request.
- The action downloads the `magic-nix-cache` daemon at run time, a dependency outside the `actions/` org. Cache rate limits (HTTP 429) or upload failures cause rebuilds, not failed jobs.
- Machines outside CI still compile terraform after each nixpkgs bump.
