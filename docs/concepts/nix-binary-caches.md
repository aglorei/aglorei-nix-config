<!-- markdownlint-disable MD013 -->
# Nix binary caches

## What it is

Every Nix store path is named by a hash of everything that went into building it. Before building a derivation, Nix asks its **substituters** (binary caches) whether they already have that exact path. If one does, and the path is signed by a key in `trusted-public-keys`, Nix downloads it instead of building it. A cache can be an HTTP server, an S3 bucket, or a local directory (`file://`), and `nix copy` moves paths between any of them.

[cache.nixos.org](https://cache.nixos.org) is the default substituter. Hydra, NixOS's build farm, fills it, but only for free software: unfree packages like terraform (BSL) are never built there, so every machine that needs them compiles them from source.

## How this repo uses it

Machines use cache.nixos.org only. The laptop and the macOS profile compile terraform once after each nixpkgs bump.

In CI, `nix-build-armin` in [`build.yml`](../../.github/workflows/build.yml) adds [Magic Nix Cache](https://github.com/DeterminateSystems/magic-nix-cache-action). It runs a local daemon that acts as an extra substituter, backed by the repository's GitHub Actions cache, and at the end of the job uploads only the paths that were built locally (substituted paths are left to cache.nixos.org). Actions cache scoping applies: a pull request reads what `main` saved, but what it saves is visible only to itself. It's pinned to the Actions cache, not FlakeHub, so the workflow stays read-only. Rationale: [ADR 0022](../adr/0022-cache-local-builds-with-magic-nix-cache.md).

## Further reading

- [Binary cache](https://nix.dev/manual/nix/stable/glossary#gloss-binary-cache) and [`nix copy`](https://nix.dev/manual/nix/stable/command-ref/new-cli/nix3-copy): Nix manual.
- [Caching dependencies to speed up workflows](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching): Actions cache limits, eviction, and branch scoping.
