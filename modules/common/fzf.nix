{
  flake.modules.homeManager.common = { pkgs, ... }: {
    programs.fzf = {
      enable = true;
      changeDirWidget = {
        command = "${pkgs.fd}/bin/fd --type d --hidden";
        options = [
          "--preview '${pkgs.erdtree}/bin/erd --color force --icons --human --hidden --truncate {}'"
        ];
      };
      fileWidget = {
        command = "${pkgs.fd}/bin/fd --type file --hidden";
        options = [
          "--preview '${pkgs.bat}/bin/bat --force-colorization --paging=never --line-range :100 {}'"
        ];
      };
    };
  };
}
