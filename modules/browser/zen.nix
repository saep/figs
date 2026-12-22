{ inputs, ... }: {
  flake.modules.homeManager.zen-browser =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      unwrapped = inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.twilight-unwrapped;
      wrapped = pkgs.wrapFirefox unwrapped { };
    in
    {
      imports = [
        inputs.zen-browser.homeModules.twilight
      ];
      programs.zen-browser = {
        enable = true;
        package = config.lib.nixGL.wrap wrapped;
        setAsDefaultBrowser = true;
        nativeMessagingHosts = lib.optionals config.programs.keepassxc.enable [ pkgs.keepassxc ];
      };
      programs.keepassxc.settings.Browser.Firefox = true;
      xdg = {
        enable = true;
        mimeApps = {
          enable = true;
          defaultApplications =
            let
              zenDesktop = [ "zen-twilight.desktop" ];
            in
            {
              "x-scheme-handler/http" = zenDesktop;
              "x-scheme-handler/https" = zenDesktop;
              "text/html" = zenDesktop;
            };
        };
      };
    };
}
