{
  # No `settings`: the configs are vendored files (btop's Noir theme comes
  # from cosmic-noir-theme, docs/adr/0013-noir-theme.md), so these modules
  # only install the packages
  programs.btop.enable = true;
  programs.fastfetch.enable = true;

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
}
