{
  flake.modules.homeManager.common = {
    programs.difftastic = {
      enable = true;
      git.enable = true;
    };
  };
}
