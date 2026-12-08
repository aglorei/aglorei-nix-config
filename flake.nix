{
  description = "aglorei's NixOS and home-manager configurations";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # The module itself needs no dependencies; these are only used by
    # impermanence's own tests, so drop them from our lock file.
    impermanence = {
      url = "github:nix-community/impermanence";
      inputs.nixpkgs.follows = "";
      inputs.home-manager.follows = "";
    };

    # Hardware quirks are fixed on master; there are no release branches.
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    # Zen is not in nixpkgs. The beta package fetches Zen's official release
    # builds; upstream recommends unstable so its Firefox base stays current.
    # See docs/adr/0009-zen-browser-from-community-flake.md.
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    ...
  } @ inputs: let
    inherit (self) outputs;

    # Standalone home-manager (no NixOS underneath), used on macOS and on
    # machines that aren't mine
    mkHome = system: modules:
      home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = [outputs.overlays.unstable-packages];
        };
        extraSpecialArgs = {inherit inputs outputs;};
        inherit modules;
      };
  in {
    overlays = import ./overlays {inherit inputs;};
    nixosModules = import ./modules/nixos;
    homeModules = import ./modules/home;

    nixosConfigurations = {
      armin = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [./hosts/armin];
      };
    };

    homeConfigurations = {
      "aglorei@macbookpro" = mkHome "aarch64-darwin" [./home/aglorei/macbookpro.nix];

      # Any user on any platform; needs --impure, which also exposes
      # currentSystem. CI evaluates it pure, as aarch64-darwin.
      portable =
        mkHome
        (
          if builtins ? currentSystem
          then builtins.currentSystem
          else "aarch64-darwin"
        )
        [./home/portable.nix];
    };
  };
}
