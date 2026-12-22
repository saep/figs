{ inputs, ... }: {
  flake.modules.homeManager.zen-browser = { pkgs, ... }: {
    imports = [
      inputs.zen-browser.homeModules.twilight
    ];
    programs.zen-browser = {
      enable = true;
      setAsDefaultBrowser = true;
      nativeMessagingHosts = [ pkgs.keepassxc ];
    };

    home.file.".mozilla/native-messaging-hosts/org.keepassxc.keepassxc_browser.json".source =
      "${pkgs.keepassxc}/lib/mozilla/native-messaging-hosts/org.keepassxc.keepassxc_browser.json";
  };
}
