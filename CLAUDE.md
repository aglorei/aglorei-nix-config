<!-- markdownlint-disable MD013 -->
# CLAUDE.md

Guidance for Claude Code in this repository. Human-facing docs start at [`README.md`](README.md).

## Validation

```sh
git add --all   # flakes only see tracked files
nix flake check
nix eval --raw '.#homeConfigurations."aglorei@macbookpro".activationPackage.drvPath'
nix eval --raw '.#homeConfigurations.portable.activationPackage.drvPath'
nix eval --raw '.#nixosConfigurations.armin-installer.config.system.build.isoImage.drvPath'
nix run nixpkgs#yamllint -- --format github --strict .
```

## Applying configuration

`sudo nixos-rebuild switch --flake .#armin` and `home-manager switch` (any configuration) mutate the live system. Only the user runs them; never run them autonomously.

## Rules

- `modules/home/dev/` must evaluate on macOS; Linux-only settings go in `modules/home/desktop/` or behind `pkgs.stdenv.hostPlatform.isLinux`.
- Significant or surprising decisions get an ADR in `docs/adr/` (see `docs/adr/README.md`). Accepted ADRs are not rewritten; supersede them.
- New technology gets a short concept doc in `docs/concepts/`; new procedures get a guide in `docs/guides/`. Update the directory README when adding files.
- Public repo: no secrets, password hashes, keys, Wi-Fi names, serials, or personal contact details.
- When moving to a new NixOS release, update `nixos-XX.YY` and `release-XX.YY` in `flake.nix` together with the home-manager commands in `README.md`, `docs/guides/macos-setup.md`, and `docs/guides/portable-setup.md`. Never change `stateVersion`.

Style conventions: [`docs/style.md`](docs/style.md).
