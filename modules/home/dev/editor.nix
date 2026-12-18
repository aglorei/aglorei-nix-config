{
  lib,
  pkgs,
  ...
}: {
  home.packages =
    [
      pkgs.neovim
      # Linter for LazyVim's nix extra; Mason cannot install it
      pkgs.statix
    ]
    # nvim-treesitter compiles parsers locally; macOS gets a compiler from the
    # Xcode command line tools, NixOS has none on PATH by default.
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [pkgs.gcc];

  # Plain Lua; lazy.nvim manages the plugins
  xdg.configFile."nvim" = {
    source = ./assets/nvim;
    recursive = true;
  };
}
