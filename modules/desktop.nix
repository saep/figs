# Applications used on desktop computers and laptops
{
  config,
  ...
}:
let
  hmModules = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.desktop =
    {
      config,
      pkgs,
      ...
    }:
    {

      imports = [
        hmModules.chromium-browser
        hmModules.zen-browser
        hmModules.keepassxc
        hmModules.wezterm
        hmModules.mpd
        hmModules.zathura
      ];

      fonts.fontconfig.enable = true;
      home.language = {
        base = "en_US.UTF-8";
      };

      xdg = {
        enable = true;
        systemDirs = {
          data = [ "${config.home.homeDirectory}/.nix-profile/share" ];
        };
        mimeApps.enable = true;
        configFile."mimeapps.list".force = true;
      };

      home.packages = with pkgs; [

        xdg-utils

        # other
        remmina
        pavucontrol

        # fonts
        pkgs.nerd-fonts.fira-code
        pkgs.nerd-fonts.hasklug
        pkgs.nerd-fonts.droid-sans-mono
      ];
    };
}
