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
        mimeApps = {
          enable = false;
          defaultApplications = {
            "text/*" = "nvim.desktop";
            "text/plain" = "nvim.desktop";
            "application/json" = "nvim.desktop";
            "applications/pdf" = "org.pwmt.zathura-pdf-mupdf.desktop";
            "x-scheme-handler/http" = "app.zen_browser.zen.desktop";
            "x-scheme-handler/https" = "app.zen_browser.zen.desktop";
            "text/html" = "app.zen_browser.zen.desktop";
          };
        };
        systemDirs = {
          data = [ "${config.home.homeDirectory}/.nix-profile/share" ];
        };
      };

      home.packages = with pkgs; [

        keepassxc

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
