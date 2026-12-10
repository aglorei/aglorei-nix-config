<!-- markdownlint-disable MD013 -->
# Style guide

## Commits and pull requests

[Conventional Commits](https://www.conventionalcommits.org/), with the first word after the type capitalized: `feat: Add Noctalia settings`, `fix: Persist bluetooth state`. Work happens on topic branches and lands through squash-merged pull requests.

## Nix

- One attribute per line in multi-attribute sets.
- Destructure only the module arguments that are used (`{pkgs, ...}:`, not `{config, lib, pkgs, ...}:` when only `pkgs` is used).
- Prefer `${}` interpolation over string concatenation.
- Keep `let ... in` bindings close to where they are used.
- Sort `imports` alphabetically within each group (flake inputs, `outputs` modules, local files), and package lists alphabetically within each commented group.
- Comments explain **why**, not what. Link a doc or upstream issue when the reason is long.
- Platform checks use `pkgs.stdenv.hostPlatform.isLinux` / `isDarwin` (the bare `stdenv.isLinux` form is deprecated).
- Dotted keys may repeat a prefix (`programs.zsh`, later `programs.git`) so each topic keeps its own commented section; don't merge them into one `programs = { ... }` block. `statix.toml` turns off the lints that disagree (`repeated_keys`, `manual_inherit_from`).
- Anything under `modules/home/dev/` must evaluate on macOS. Linux-only settings belong in `modules/home/desktop/` or behind a platform check.

## Documentation

See the table in the [root README](../README.md#documentation) for where each kind of doc lives.

- First line of every markdown file: `<!-- markdownlint-disable MD013 -->`.
- No em dashes; use commas, semicolons, colons, or parentheses.
- Shell commands use long-form options (`--recursive`, not `-r`) where the tool offers them.
- Tables that list files or directories in this repo are sorted alphabetically by path. Tables with a meaningful order (numbered ADRs, layers, steps) keep it.
- Concept docs stay around one screen: define the term, show how this repo uses it, link out for depth. Don't restate the Arch wiki or the NixOS manual.
- ADRs are not edited after acceptance except to change their status; a changed decision gets a new ADR that supersedes the old one.

## Public repository hygiene

This repository is public. Never commit secrets, password hashes, private keys, Wi-Fi names, serial numbers, or personal contact details. Machine secrets live on the laptop under `/persist/secrets/`; SSH host entries live in the untracked `~/.ssh/config.local`.

## YAML

Enforced by `yamllint` in CI using [`.yamllint.yml`](../.yamllint.yml). Run locally with:

```sh
nix run nixpkgs#yamllint -- --format github --strict .
```
