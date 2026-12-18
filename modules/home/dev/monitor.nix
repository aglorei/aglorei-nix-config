{
  # No `settings`: the configs are vendored files in ./assets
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
