{inputs, ...}: {
  # Unstable nixpkgs set declared in flake inputs, accessed as `pkgs.unstable.<name>`
  unstable-packages = final: _prev: {
    unstable = import inputs.nixpkgs-unstable {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
  };
}
