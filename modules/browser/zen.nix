{ inputs, ... }: {
  flake.modules.homeManager.zen-browser =
    {
      config,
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
        nativeMessagingHosts = [ pkgs.keepassxc ];
      };
    };
}
