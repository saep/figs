{ inputs, ... }: {
  flake.modules.homeManager.zen-browser =
    { config, pkgs, ... }:
    let
      zenPkg = inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.twilight;
    in
    {
      imports = [
        inputs.zen-browser.homeModules.twilight
      ];
      programs.zen-browser = {
        enable = true;
        package = config.lib.nixGL.wrap zenPkg;
        setAsDefaultBrowser = true;
        nativeMessagingHosts = [ pkgs.keepassxc ];
      };
    };
}
