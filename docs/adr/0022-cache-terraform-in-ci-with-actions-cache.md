<!-- markdownlint-disable MD013 -->
# 0022. Cache terraform's build output in CI with `actions/cache`

- **Status:** Superseded by [0023](0023-replace-terraform-with-opentofu.md)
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

**`nix-build-armin` caches terraform's output with `actions/cache`**, in [`build.yml`](../../.github/workflows/build.yml). The cache key is terraform's store path (`nix eval --raw '.#nixosConfigurations.armin.pkgs.terraform.outPath'`, the same path armin uses because home-manager has `useGlobalPkgs = true`), so any change to its inputs gives a new key. On a hit, `nix copy --from` imports the cached `file://` store before the build, and Nix finds terraform already valid. On a miss, `nix copy --to` exports terraform's closure after the build, and `actions/cache` saves it when the job ends. That's one cache entry of about 35 MiB per nixpkgs revision and scope.

**`nix-build-armin-installer` has no cache step.** It doesn't include terraform, and the paths it builds locally (`install-armin`, the squashfs, and the ISO) embed the commit, so they would never be hit.

## Alternatives considered

- **Magic Nix Cache, pinned to the GitHub Actions cache:** tried first, on #95. It serves the whole cache as a substituter, so Nix looked up each of armin's ~2,500 paths in the Actions cache, and GitHub's rate limit (`ResourceExhausted`) disabled it for the rest of the run before terraform was built. Nothing was uploaded, and the job took 10m14s. Every armin build makes those lookups, so this would recur.
- **Caching the whole store (for example `nix-community/cache-nix-action`):** cache.nixos.org already serves 5.6 GiB in under three minutes, and a full store wouldn't fit comfortably in 10 GB.
- **Cachix or another external binary cache:** needs a signing key secret. It would also spare the laptop and macOS from compiling terraform.
- **Replacing terraform with OpenTofu, or skipping its tests with `doCheck = false`:** changes tooling or drops upstream checks; a separate decision.

## Consequences

- A run on an unchanged `flake.lock` substitutes terraform, and `nix-build-armin` should take about four minutes.
- After a nixpkgs bump, terraform still compiles once in the pull request and once more on `main`, because a pull request's cache entries are visible only to that pull request.
- Only terraform is cached. Another package that cache.nixos.org lacks (unfree or overlaid) needs its own key, or these steps generalized.
- Importing with `--no-check-sigs` relies on the runner user being trusted by the Nix daemon, which the Determinate installer action configures.
- Machines outside CI still compile terraform after each nixpkgs bump.
