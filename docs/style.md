<!-- markdownlint-disable MD013 -->
# Style guide

## Commits and pull requests

[Conventional Commits](https://www.conventionalcommits.org/), with the first word after the type capitalized: `feat: Add Noctalia settings`, `fix: Persist bluetooth state`. Work happens on topic branches and lands through squash-merged pull requests.

## Comments

Applies to every language here (Nix, Lua, shell, YAML, config files). Based on McConnell's comment kinds (*Code Complete*, 2nd ed., ch. 32) and Ousterhout's rule that a comment says what the code can't (*A Philosophy of Software Design*, ch. 13).

Keep a comment that gives:

- **Intent**: why this value or workaround, or why not the obvious alternative.
- **What the code can't hold**: upstream bugs and limits, hardware facts, values that must match another file ("matches `gaps_out` in settings.lua"), and constraints a later edit could quietly break.
- **Provenance**: where vendored or adapted code came from, and any local changes.
- **Group labels** in long lists (packages, keybinds, palette roles), and a one-line summary above a long block such as a workflow job.

Remove a comment that:

- Repeats the code or the option name.
- Explains how a well-known tool works, when its own docs already cover that.
- Restates an ADR or guide. Link an ADR once, where the decision is put in place (for example `palette.nix` for Noir), and elsewhere only if the code would look wrong without it.
- Is starter-template text or commented-out code; git keeps history.

Form:

- One or two lines. A reason that needs more belongs in a doc, with a link.
- Above the code it explains; trailing comments only for short labels on data.
- Leave upstream comments in vendored and generated files alone (`hardware-configuration.nix`, `btop.conf`, the Noir theme files); only their provenance header is ours.

## Nix

- One attribute per line in multi-attribute sets.
- Destructure only the module arguments that are used (`{pkgs, ...}:`, not `{config, lib, pkgs, ...}:` when only `pkgs` is used).
- Prefer `${}` interpolation over string concatenation.
- Keep `let ... in` bindings close to where they are used.
- Sort `imports` alphabetically within each group (flake inputs, `outputs` modules, local files), and package lists alphabetically within each commented group.
- Platform checks use `pkgs.stdenv.hostPlatform.isLinux` / `isDarwin` (the bare `stdenv.isLinux` form is deprecated).
- Dotted keys may repeat a prefix (`programs.zsh`, later `programs.git`) so each topic keeps its own commented section; don't merge them into one `programs = { ... }` block. Palette mappings likewise keep `red = noir.red;` beside renamed entries like `green = noir.sage;` so every role reads the same. `statix.toml` turns off the lints that disagree (`repeated_keys`, `manual_inherit_from`).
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
