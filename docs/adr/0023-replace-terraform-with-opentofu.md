<!-- markdownlint-disable MD013 -->
# 0023. Replace terraform with OpenTofu

- **Status:** Accepted
- **Date:** 2026-12-21
- **Supersedes:** [0022](0022-cache-terraform-in-ci-with-actions-cache.md)

## Context

`pkgs.terraform` in [`modules/home/dev/packages.nix`](../../modules/home/dev/packages.nix) is BSL-licensed, so Hydra doesn't build it and cache.nixos.org has no binary. Every nixpkgs bump made each machine compile it from source: armin, the macOS profile, and CI. [ADR 0022](0022-cache-terraform-in-ci-with-actions-cache.md) cached terraform's output in `nix-build-armin` with `actions/cache`, which fixed CI on an unchanged `flake.lock` but still compiled after every bump, and didn't help the machines at all (#96).

`pkgs.opentofu` is MPL-licensed, so Hydra builds it for both Linux and macOS and it substitutes from cache.nixos.org like the rest of the closure. It installs a `tofu` binary, which doesn't collide with `terraform`.

## Decision

**The dev profile installs `pkgs.opentofu` instead of `pkgs.terraform`**; `pkgs.terraform-docs` (MIT, cached) stays. The move happened in two steps: #99 installed both while repositories migrated to OpenTofu, and this change removes terraform.

**`nix-build-armin` in [`build.yml`](../../.github/workflows/build.yml) drops ADR 0022's cache steps** (the store path eval, `actions/cache`, and both `nix copy` calls), since nothing in armin's closure compiles from source anymore.

## Alternatives considered

- **Keep terraform and ADR 0022's cache:** CI still compiles terraform twice per nixpkgs bump (once in the pull request, once on `main`), and every machine compiles it locally.
- **Cachix or another external binary cache for terraform:** would spare the machines, but needs a signing key secret and an external service for one package.
- **Build terraform with `doCheck = false`:** shortens the compile but drops upstream checks, and still compiles everywhere.

## Consequences

- No machine or CI run compiles terraform or OpenTofu; `nix-build-armin` substitutes everything except configuration derivations.
- `build.yml` has no package-specific caching. If another package that compiles from source and isn't on cache.nixos.org joins the closure, ADR 0022's approach is the starting point.
- Repositories use `tofu` instead of `terraform`. A repository that needs terraform itself can get it from a `nix shell` or its own dev shell.
