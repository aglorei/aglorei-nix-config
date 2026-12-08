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
    # Identity and signing are per person: home/aglorei/global.nix for my
    # machines, ~/.config/git/config.local elsewhere (home/portable.nix)
    settings = {
      init.defaultBranch = "main";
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
