{ config, ... }:
let
  inherit (config.saep) saepfigsDir;
in
{
  flake.modules.homeManager.wezterm = { config, pkgs, ... }: {

    catppuccin.wezterm.enable = false; # builtin

    programs.wezterm = {
      enable = true;
      # error message when trying to source non-existent file
      enableBashIntegration = false;
      enableZshIntegration = false;
      package = config.lib.nixGL.wrap pkgs.wezterm;
    };

    xdg.configFile."wezterm/wezterm.lua".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/${saepfigsDir}/wezterm/wezterm.lua";
  };
}
