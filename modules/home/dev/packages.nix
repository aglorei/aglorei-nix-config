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
      # Self-updater is disabled by the nixpkgs wrapper; updates come with flake.lock
      pkgs.claude-code
      pkgs.gh
      pkgs.github-copilot-cli
      pkgs.google-cloud-sdk

      # Containers
      pkgs.kubectl

      # Diagnostic
      pkgs.btop
      pkgs.fastfetch
      pkgs.pstree

      # Fonts
      pkgs.nerd-fonts.mononoki

      # Network
      pkgs.arp-scan
      pkgs.inetutils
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

      # Terraform
      pkgs.terraform
      pkgs.terraform-docs

      # Utility
      pkgs.fasd
      pkgs.fd
      pkgs.fzf
      pkgs.jq
      pkgs.ripgrep
      pkgs.tree
    ]
    # On NixOS, wireshark comes from the system module (modules/nixos/base.nix)
    ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [pkgs.wireshark];

  xdg.configFile = {
    "btop" = {
      source = ./assets/btop;
      recursive = true;
    };
    "fastfetch" = {
      source = ./assets/fastfetch;
      recursive = true;
    };
  };

  # Lets fonts installed through home.packages be discovered on Linux
  fonts.fontconfig.enable = lib.mkDefault pkgs.stdenv.hostPlatform.isLinux;
}
