<!-- markdownlint-disable MD013 -->
# 0001. Record architecture decisions

- **Status:** Accepted
- **Date:** 2026-12-04

## Context

`armin` is my first Linux daily driver and my first NixOS install. Many early choices (disk layout, impermanence, desktop) are hard to change later and easy to forget the reasoning for. The previous dotfiles repo recorded what was configured but not why.

## Decision

Record significant decisions as lightweight [Architecture Decision Records](https://adr.github.io/) in `docs/adr/`, using [`template.md`](template.md). "Significant" means: hard to reverse, surprising to a future reader, or chosen over a reasonable alternative.

## Alternatives considered

- **Comments in Nix files only:** good for one line's reasoning, poor for trade-offs that span several files.
- **No written rationale:** cheapest now, most expensive when revisiting a decision.

## Consequences

Each meaningful change comes with a short ADR. Small, obvious changes (adding a package) do not need one.
