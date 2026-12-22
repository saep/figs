{ config, ... }:
let
  inherit (config.saep) saepfigsDir;
in
{
  flake.modules.homeManager.common = { config, pkgs, ... }: {
    home.packages = with pkgs; [
      shellcheck
      bash-language-server
    ];
    programs = {
      readline = {
        enable = false; # carapace should handle completions
        variables = {
          show-all-if-ambiguous = true;
          menu-complete-display-prefix = true;
          colored-completion-prefix = true;
          colored-stats = true;
        };
        extraConfig = ''
          TAB: menu-complete
        '';
      };
      bash = {
        enable = true;
        enableCompletion = true;
        historySize = 10000000;
        historyControl = [
          "erasedups"
          "ignorespace"
          "ignoredups"
        ];
        historyIgnore = [
          "j"
          "br"
          "ls"
          "cd"
          "exit"
          ":wq"
          ":w"
          ":q"
          "z"
        ];
        shellOptions = [
          "histappend"
          "checkwinsize"
          "extglob"
          "globstar"
        ];
        sessionVariables =
          let
            editor = "${config.home.homeDirectory}/.nix-profile/bin/nvim";
          in
          {
            EDITOR = editor;
            VISUAL = editor;
            MANPAGER = "${editor} +Man!";
            FLAKE_PATH = "${saepfigsDir}";
            GOPATH = "${config.home.homeDirectory}/.cache/go";
            GOBIN = "${config.home.homeDirectory}/.local/bin";
            SDL_JOYSTICK_HIDAPI = "0";
          };
        shellAliases = {
          g = "git";
          e = "$EDITOR";
        };
        initExtra = ''
          export PATH="$HOME/.local/bin:$PATH"

          PROMPT_COMMAND="''${PROMPT_COMMAND:+$PROMPT_COMMAND$';'}history -a;history -c;history -r"
          PROMPT_COMMAND="''${PROMPT_COMMAND/;;/;}"
          export PROMPT_COMMAND

          bind -x '"\C-g":"br"'

          unset LD_LIBRARY_PATH
          unset LIBVA_DRIVERS_PATH
          unset LIBGL_DRIVERS_PATH
        '';
      };
    };
  };
}
