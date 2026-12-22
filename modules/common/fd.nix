{
  flake.modules.homeManager.common = {
    programs.fd = {
      enable = true;
      ignores = [
        ".git/"
        ".jj/"
        "target/"
      ];
    };
  };
}
