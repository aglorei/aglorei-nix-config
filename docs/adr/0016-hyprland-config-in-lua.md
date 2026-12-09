<!-- markdownlint-disable MD013 -->
# 0016. Write the Hyprland configuration in Lua

- **Status:** Accepted
- **Date:** 2026-12-09

## Context

Hyprland 0.55 added Lua as a configuration language and announced that the hyprlang format (`hyprland.conf`) would be supported for one to two more releases and then dropped, with no new features added to it in the meantime ([Lua-ification of Hyprland configs](https://hypr.land/news/26_lua/), [Hyprland 0.55](https://hypr.land/news/update55/)). home-manager followed: `wayland.windowManager.hyprland.configType` defaults to `"lua"` for `home.stateVersion` 26.05 and later, and writes `~/.config/hypr/hyprland.lua`.

The configuration from [ADR 0006](0006-cosmic-and-hyprland-noctalia-sessions.md) was written as hyprlang-style attributes in home-manager's `settings` option. Under the Lua format those attributes are rendered as `hl.<name>(...)` calls, so names like `$mod` and `exec-once` produce invalid Lua.

## Decision

Write the configuration as plain Lua files in [`modules/home/desktop/hyprland/`](../../modules/home/desktop/hyprland) and load them through home-manager's `extraLuaFiles`, which writes each file under `~/.config/hypr/` and `require`s it from the generated `hyprland.lua`. `settings` stays empty, and [`hyprland.nix`](../../modules/home/desktop/hyprland.nix) sets `configType = "lua"` explicitly so the format doesn't depend on `stateVersion`.

The Hyprland and portal packages still come from the NixOS module, with `package = null` and `portalPackage = null` on the home-manager side, as the [Hyprland wiki recommends](https://wiki.hypr.land/nix/configuring-hyprland-with-home-manager/).

## Alternatives considered

- **Lua through home-manager's `settings`:** each call becomes a Nix attribute, with `_args` and `lib.generators.mkLuaInline` for anything beyond a single table argument. Binds, loops, and callbacks end up as Lua code inside Nix strings, which is harder to read than the Lua itself.
- **Keep hyprlang (`configType = "hyprlang"`):** only postpones the migration, since upstream is dropping the format.

## Consequences

- The configuration reads like the examples on the Hyprland wiki, and loops and helpers are ordinary Lua.
- Lua syntax errors only appear when Hyprland loads the file; `nix flake check` doesn't parse it. A bad file sends Hyprland into its emergency binds, with COSMIC still available at the greeter.
- home-manager only generates `.luarc.json` (the language server's pointer to Hyprland's API stubs) when it owns the Hyprland package, and it writes it to `~/.config/hypr/`, not where the files are edited. Instead, [`modules/home/desktop/hyprland/.luarc.json`](../../modules/home/desktop/hyprland/.luarc.json) points the language server at the stubs of the system's Hyprland (`/run/current-system/sw/share/hypr/stubs`). Completion therefore matches the last `nixos-rebuild switch`, not an unapplied flake update, and only works on armin.
- The Lua API is new and may change between Hyprland releases; check the release notes when updating nixpkgs.
