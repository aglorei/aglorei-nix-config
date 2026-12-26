<!-- markdownlint-disable MD013 -->
# Nix binary caches

## What it is

Every Nix store path is named by a hash of everything that went into building it. Before building a derivation, Nix asks its **substituters** (binary caches) whether they already have that exact path. If one does, and the path is signed by a key in `trusted-public-keys`, Nix downloads it instead of building it. A cache can be an HTTP server, an S3 bucket, or a local directory (`file://`), and `nix copy` moves paths between any of them.

[cache.nixos.org](https://cache.nixos.org) is the default substituter. Hydra, NixOS's build farm, fills it, but only for free software: unfree packages are never built there, so every machine that needs them builds them itself. For a package that repackages an upstream release binary, that build is little more than a download; for one compiled from source, it can take minutes.

## How this repo uses it

Machines and CI use cache.nixos.org only. Everything compiled from source in the closure is free software, so it substitutes; the unfree packages that remain (`claude-code`, `github-copilot-cli`) repackage upstream release binaries. CI used to keep a one-package `actions/cache` binary cache for terraform, which compiled from source after every nixpkgs bump ([ADR 0022](../adr/0022-cache-terraform-in-ci-with-actions-cache.md)); replacing terraform with OpenTofu removed it ([ADR 0023](../adr/0023-replace-terraform-with-opentofu.md)).

## Further reading

- [Binary cache](https://nix.dev/manual/nix/stable/glossary#gloss-binary-cache) and [`nix copy`](https://nix.dev/manual/nix/stable/command-ref/new-cli/nix3-copy): Nix manual.
- [Caching dependencies to speed up workflows](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching): Actions cache limits, eviction, and branch scoping.
