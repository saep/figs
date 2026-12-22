{
  flake.modules.homeManager.ghostty = { config, pkgs, ... }: {
    programs.kitty = {
      enable = true;
      package = config.lib.nixGL.wrap pkgs.kitty;
      font = {
        name = "Hasklug Nerd Font";
        size = 14;
      };
      settings = {
        enable_audio_bell = false;
      };
    };
  };
}
