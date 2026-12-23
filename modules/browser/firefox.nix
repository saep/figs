{ inputs, ... }: {
  flake.modules.homeManager.firefox-browser =
    {
      pkgs,
      config,
      lib,
      ...
    }:
    {
      imports = [
        inputs.zen-browser.homeModules.twilight
      ];

      catppuccin.firefox.profiles.default.enable = false;

      programs.firefox = {
        enable = true;
        nativeMessagingHosts = lib.optionals config.programs.keepassxc.enable [ pkgs.keepassxc ];
        package = config.lib.nixGL.wrap pkgs.firefox;
        configPath = "${config.xdg.configHome}/mozilla/firefox";
        profiles = {
          default = {
            id = 0;
            settings = {
              "browser.aboutConfig.showWarning" = false;
              "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
              "browser.search.suggest.enabled" = false; # they are terrible for advanced users
              "browser.startup.page" = 3; # restore previous tabs and windows
              "browser.urlbar.placeholderName" = "DuckDuckGo";
              "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
              "media.videocontrols.picture-in-picture.video-toggle.enabled" = false;
              "media.hardwaremediakeys.enabled" = true;
              "sidebar.verticalTabs" = true;
              "sidebar.main.tools" = "";
            };
            userChrome = ''
              #TabsToolbar
              {
                visibility: collapse;
              }
              #statuspanel[type="overLink"] #statuspanel-label
              #statuspanel[type="status"] #statuspanel-label[value^="Look"],
              #statuspanel[type="status"] #statuspanel-label[value^="Connect"],
              #statuspanel[type="status"] #statuspanel-label[value^="Send"],
              #statuspanel[type="status"] #statuspanel-label[value^="Transfer"],
              #statuspanel[type="status"] #statuspanel-label[value^="Read"],
              #statuspanel[type="status"] #statuspanel-label[value^="Wrote"],
              #statuspanel[type="status"] #statuspanel-label[value^="Wait"],
              #statuspanel[type="status"] #statuspanel-label[value*="TLS handshake"],
              #statuspanel[type="status"] #statuspanel-label[value*="FTP transaction"] {
              display:none!important;
              }
            '';
            extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
              consent-o-matic
              darkreader
              foxyproxy-standard
              floccus
              keepassxc-browser
              privacy-badger
              sponsorblock
              vimium
              ublock-origin
            ];
          };
        };
      };
      programs.keepassxc.settings.Browser.Mozilla = true;
    };
}
