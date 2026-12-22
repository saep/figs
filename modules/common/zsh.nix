{
  flake.modules.homeManager.common = { lib, ... }: {
    programs = {
      zsh = {
        enable = false;
        dotDir = ".config/zsh";
        syntaxHighlighting.enable = true;
        initContent = ''
          ${lib.strings.fileContents ../../zsh/zshrc}
        '';
      };
    };
  };
}
