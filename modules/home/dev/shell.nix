{
  lib,
  pkgs,
  ...
}: let
  noir = import ./theme/palette.nix;

  # "#RRGGBB" -> "r;g;b" for 24-bit SGR codes in LS_COLORS
  rgb = hex: lib.concatMapStringsSep ";" (i: toString (lib.fromHexString (builtins.substring i 2 hex))) [1 3 5];
  fg = hex: "38;2;${rgb hex}";
  # Map each extension in `exts` to the same SGR style
  extStyles = style: exts: map (ext: "*.${ext}=${style}") exts;

  # File colors for GNU ls, tree, fd, and the zsh completion menu, after
  # cosmic-noir-theme's zsh/noir.zsh; orphaned links use red (ADR 0013)
  lsColors = lib.concatStringsSep ":" (
    [
      "di=1;${fg noir.greysage}"
      "ln=3;${fg noir.khaki}"
      "ex=1;${fg noir.orange}"
      "or=9;${fg noir.red}"
    ]
    ++ extStyles "4;${fg noir.ember}" ["zip" "tar" "gz" "xz" "7z" "deb"]
    ++ extStyles (fg noir.muted) ["png" "jpg" "jpeg" "webp" "gif"]
    ++ extStyles "3;${fg noir.muted}" ["mp4" "mkv"]
    ++ extStyles (fg noir.sage) ["rs" "py" "js" "ts" "sh" "nix"]
    ++ extStyles (fg noir.pale) ["md" "txt"]
  );
in {
  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      # Remap the color names starship's default styles use onto Noir
      palette = "noir";
      palettes.noir = {
        black = noir.black;
        red = noir.red;
        green = noir.sage;
        yellow = noir.khaki;
        blue = noir.greysage;
        purple = noir.ember;
        cyan = noir.greysage;
        white = noir.fg;
        orange = noir.orange;
      };
      aws.symbol = "  ";
      buf.symbol = " ";
      c.symbol = " ";
      cmake.symbol = " ";
      conda.symbol = " ";
      crystal.symbol = " ";
      dart.symbol = " ";
      directory.read_only = " 󰌾";
      docker_context.symbol = " ";
      elixir.symbol = " ";
      elm.symbol = " ";
      fennel.symbol = " ";
      fossil_branch.symbol = " ";
      git_branch.symbol = " ";
      git_commit.tag_symbol = "  ";
      golang.symbol = " ";
      guix_shell.symbol = " ";
      haskell.symbol = " ";
      haxe.symbol = " ";
      hg_branch.symbol = " ";
      hostname.ssh_symbol = " ";
      java.symbol = " ";
      julia.symbol = " ";
      kotlin.symbol = " ";
      lua.symbol = " ";
      memory_usage.symbol = "󰍛 ";
      meson.symbol = "󰔷 ";
      nim.symbol = "󰆥 ";
      nix_shell.symbol = " ";
      nodejs.symbol = " ";
      ocaml.symbol = " ";
      os.symbols = {
        Alpaquita = " ";
        Alpine = " ";
        AlmaLinux = " ";
        Amazon = " ";
        Android = " ";
        Arch = " ";
        Artix = " ";
        CentOS = " ";
        Debian = " ";
        DragonFly = " ";
        Emscripten = " ";
        EndeavourOS = " ";
        Fedora = " ";
        FreeBSD = " ";
        Garuda = "󰛓 ";
        Gentoo = " ";
        HardenedBSD = "󰞌 ";
        Illumos = "󰈸 ";
        Kali = " ";
        Linux = " ";
        Mabox = " ";
        Macos = " ";
        Manjaro = " ";
        Mariner = " ";
        MidnightBSD = " ";
        Mint = " ";
        NetBSD = " ";
        NixOS = " ";
        OpenBSD = "󰈺 ";
        openSUSE = " ";
        OracleLinux = "󰌷 ";
        Pop = " ";
        Raspbian = " ";
        Redhat = " ";
        RedHatEnterprise = " ";
        RockyLinux = " ";
        Redox = "󰀘 ";
        Solus = "󰠳 ";
        SUSE = " ";
        Ubuntu = " ";
        Unknown = " ";
        Void = " ";
        Windows = "󰍲 ";
      };
      package.symbol = "󰏗 ";
      perl.symbol = " ";
      php.symbol = " ";
      pijul_channel.symbol = " ";
      python.symbol = " ";
      rlang.symbol = "󰟔 ";
      ruby.symbol = " ";
      rust.symbol = "󱘗 ";
      scala.symbol = " ";
      swift.symbol = " ";
      zig.symbol = " ";
      gradle.symbol = " ";
    };
  };

  programs.zsh = {
    enable = true;
    shellAliases = {
      # list: `-G` means color on BSD ls (macOS) but "hide group" on GNU ls
      ls =
        if pkgs.stdenv.hostPlatform.isDarwin
        then "ls -G"
        else "ls --color=auto";
      ll = "ls -alhHF";

      # grep
      egrep = "egrep --color";
      fgrep = "fgrep --color";
      grep = "grep --color";

      # file utils
      rm = "rm -i";
      mv = "mv -i";
      cp = "cp -i";
      ln = "ln -i";

      # tmux
      hack = "tmux a -t hack || tmux new -s hack";
    };
    syntaxHighlighting = {
      enable = true;
      # Noir, after cosmic-noir-theme's zsh/noir.zsh: orange for commands,
      # sage for strings; unknown commands use red (ADR 0013)
      styles = {
        command = "fg=${noir.orange}";
        builtin = "fg=${noir.orange}";
        alias = "fg=${noir.orange}";
        function = "fg=${noir.orange}";
        hashed-command = "fg=${noir.orange}";
        suffix-alias = "fg=${noir.orange},underline";
        precommand = "fg=${noir.sage},underline";
        reserved-word = "fg=${noir.greysage},bold";
        unknown-token = "fg=${noir.red},bold,underline";
        path = "fg=${noir.pale},underline";
        globbing = "fg=${noir.ember}";
        history-expansion = "fg=${noir.ember}";
        single-hyphen-option = "fg=${noir.muted}";
        double-hyphen-option = "fg=${noir.muted}";
        single-quoted-argument = "fg=${noir.sage}";
        double-quoted-argument = "fg=${noir.sage}";
        dollar-quoted-argument = "fg=${noir.sage}";
        commandseparator = "fg=${noir.muted}";
        redirection = "fg=${noir.muted}";
        comment = "fg=${noir.dim}";
      };
    };
    sessionVariables.LS_COLORS = lsColors;
    # Color the completion menu with LS_COLORS (runs after oh-my-zsh)
    initContent = ''
      zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS}
    '';
    oh-my-zsh = {
      enable = true;
      plugins = ["git"];
    };
  };

  # Key bindings (Ctrl-R history, Ctrl-T files, Alt-C cd) and `**` completion;
  # replaces oh-my-zsh's fzf plugin, which loaded the same bindings
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  # Frecency directory jumping: `z <query>`, or `zi` to pick with fzf
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };
}
