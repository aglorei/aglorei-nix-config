# Tools that are only installed; a tool moves to its topic module once it gets configuration
{
  lib,
  pkgs,
  ...
}: {
  home.packages =
    [
      # Archive
      pkgs.unzip

      # Client
      pkgs.awscli2
      pkgs.azure-cli
      pkgs.claude-code
      pkgs.github-copilot-cli
      pkgs.google-cloud-sdk

      # Containers
      pkgs.kubectl

      # Diagnostic
      pkgs.pstree

      # Network
      pkgs.arp-scan
      pkgs.inetutils
      pkgs.magic-wormhole
      pkgs.nmap

      # NodeJS
      pkgs.nodejs

      # Python
      pkgs.poetry
      pkgs.python3

      # Rust
      pkgs.cargo

      # SCM
      pkgs.pre-commit

      # Terraform / OpenTofu
      # terraform stays until repositories finish moving to OpenTofu (#96)
      pkgs.opentofu
      pkgs.terraform
      pkgs.terraform-docs

      # Utility
      # On btrfs hosts, use --limit-filesystem, or bind mounts count twice
      pkgs.dust
      pkgs.fd
      pkgs.jq
      pkgs.ripgrep
      pkgs.tree
    ]
    # On NixOS, wireshark comes from the system module (modules/nixos/base.nix)
    ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [pkgs.wireshark];
}
