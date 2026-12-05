<!-- markdownlint-disable MD013 -->
# 0008. Defer Secure Boot and TPM unlock until the system is stable

- **Status:** Accepted
- **Date:** 2026-12-04

## Context

Secure Boot (firmware only runs signed boot images) and TPM2 unlock (the laptop's security chip releases the disk key if the boot chain is untampered) together give a laptop "encrypted but no passphrase prompt" convenience without giving up protection against tampering. On NixOS, Secure Boot needs [lanzaboote](https://github.com/nix-community/lanzaboote), because the NixOS installer ISO and stock systemd-boot images are unsigned. Framework's install guide requires Secure Boot to be **disabled** to boot the installer.

Debugging a boot chain that involves a new laptop, LUKS, impermanence, and Secure Boot all at once makes failures hard to attribute.

## Decision

Install with Secure Boot disabled, plain systemd-boot, and a LUKS passphrase. Once the system has been stable for a while, add lanzaboote and enroll the TPM with `systemd-cryptenroll`, keeping the passphrase as a fallback. `/var/lib/sbctl` (where the Secure Boot keys will live) is already listed in [`persistence.nix`](../../hosts/armin/persistence.nix) so the keys survive root wipes when that time comes.

## Alternatives considered

- **Set it up during install:** fewer reboots later, but more moving parts during the riskiest step.
- **Never:** acceptable for many people, but leaves the boot chain unverified on a laptop that travels.

## Consequences

- Passphrase at every boot until then.
- A follow-up ADR will record the Secure Boot and TPM setup and supersede this one.
