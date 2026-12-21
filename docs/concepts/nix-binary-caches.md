<!-- markdownlint-disable MD013 -->
# Nix binary caches

## What it is

Every Nix store path is named by a hash of everything that went into building it. Before building a derivation, Nix asks its **substituters** (binary caches) whether they already have that exact path. If one does, and the path is signed by a key in `trusted-public-keys`, Nix downloads it instead of building it. A cache can be an HTTP server, an S3 bucket, or a local directory (`file://`), and `nix copy` moves paths between any of them.

[cache.nixos.org](https://cache.nixos.org) is the default substituter. Hydra, NixOS's build farm, fills it, but only for free software: unfree packages like terraform (BSL) are never built there, so every machine that needs them compiles them from source.

## How this repo uses it

Machines use cache.nixos.org only. The laptop and the macOS profile compile terraform once after each nixpkgs bump. OpenTofu (MPL), installed alongside it while repositories migrate, is free, so it substitutes like the rest of the closure.

In CI, `nix-build-armin` in [`build.yml`](../../.github/workflows/build.yml) keeps a one-package binary cache for terraform. After a build, `nix copy --to file://...` writes terraform's closure to a directory as a binary cache, and [`actions/cache`](https://github.com/actions/cache) saves that directory under a key made from terraform's store path. The next run with the same nixpkgs restores the directory and imports it with `nix copy --from`, so Nix never needs to build terraform. Actions cache scoping applies: a pull request reads what `main` saved, but what it saves is visible only to itself. Rationale: [ADR 0022](../adr/0022-cache-terraform-in-ci-with-actions-cache.md).

## Further reading

- [Binary cache](https://nix.dev/manual/nix/stable/glossary#gloss-binary-cache) and [`nix copy`](https://nix.dev/manual/nix/stable/command-ref/new-cli/nix3-copy): Nix manual.
- [Caching dependencies to speed up workflows](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching): Actions cache limits, eviction, and branch scoping.
