{
  flake.modules.homeManager.common = {
    programs.carapace = {
      enable = true;
      enableNushellIntegration = false; # done manually to hide deprecations
    };
  };
}
