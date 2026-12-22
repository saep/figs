{
  flake.modules.homeManager.common = {
    programs.starship = {
      enable = true;
      settings = {
        # Remove this line to disable the default prompt format
        format = "$all";
      };
    };
  };
}
