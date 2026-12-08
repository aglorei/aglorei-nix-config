{
  config,
  pkgs,
  ...
}: {
  programs.gpg.enable = true;

  services.gpg-agent = {
    enable = true;
    # Linux desktops get a graphical prompt (backed by gcr, see
    # modules/nixos/desktop/default.nix); macOS keeps the terminal prompt.
    pinentry.package =
      if pkgs.stdenv.hostPlatform.isDarwin
      then pkgs.pinentry-curses
      else pkgs.pinentry-gnome3;
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "aglorei";
        email = "10876966+aglorei@users.noreply.github.com";
        signingKey = "E9D93DFD65E441AC3F30E71F7C210B28ED8839A2";
      };
      init.defaultBranch = "main";
      commit.gpgSign = true;
      core = {
        editor = "nvim";
        excludesFile = "${config.xdg.configHome}/git/ignore";
      };
    };
  };

  # The module also registers `gh auth git-credential` as git's credential
  # helper for github.com, so HTTPS remotes use gh's login
  programs.gh.enable = true;

  xdg.configFile."git/ignore".source = ./assets/git/ignore;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    # Host entries stay out of this public repo, in ~/.ssh/config.local
    includes = ["config.local"];
  };
}
