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

        # cosmic media applet always choses the browser and I almost always want mpd,
        # as a workaround I bind the media keys to call mpc
        mpc

        # other
        remmina
        pavucontrol

        # fonts
        pkgs.nerd-fonts.fira-code
        pkgs.nerd-fonts.hasklug
        pkgs.nerd-fonts.droid-sans-mono
      ];

      programs = {
        ncmpcpp = {
          enable = true;
        };
        zathura = {
          enable = true;
          options = {

            # -*- mode: conf-space -*-

            # Based on, edited by me (saep):
            # Dark theme made in the spirit of 'alect-dark':
            # <https://github.com/alezost/alect-themes>.

            default-bg = "#1E1E1E";
            default-fg = "#D4D4CF";
            inputbar-bg = "#1E1E1E";
            inputbar-fg = "#D4D4CF";
            statusbar-bg = "#1E1E1E";
            statusbar-fg = "#D4D4CF";

            completion-bg = "#464646";
            completion-fg = "#d5d2be";
            completion-group-bg = "#464646";
            completion-group-fg = "#099709";
            completion-highlight-bg = "#6f6f6f";
            completion-highlight-fg = "#d5d2be";

            notification-bg = "#464646";
            notification-fg = "#f6f0e1";
            notification-warning-bg = "#464646";
            notification-warning-fg = "#e8e815";
            notification-error-bg = "#c64242";
            notification-error-fg = "#f6f0e1";

            index-bg = "#1E1E1E";
            index-fg = "#D4D4CF";
            index-active-bg = "#1E1E1E";
            index-active-fg = "#D4D4CF";

            recolor-lightcolor = "#1E1E1E";
            recolor-darkcolor = "#D4D4CF";
          };
        };
      };
      services = {
        mpd = {
          enable = true;
          musicDirectory = "${config.home.homeDirectory}/Music";
          extraConfig = ''
            audio_output {
              type "pulse"
              name "PA"
            }
          '';
        };
        mpdris2 = {
          enable = true;
        };
        pueue = {
          enable = true;
          settings = {
            daemon = {
              default_parallel_tasks = 6;
            };
          };
        };
      };
    };
}
