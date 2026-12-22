{ ... }: {
  flake.modules.homeManager.chromium-browser = { config, pkgs, ... }: {
    xdg = {
      enable = true;
      desktopEntries = {
        whatsapp = {
          name = "Whatsapp";
          exec = ''${config.programs.chromium.package}/bin/chromium --app=https://web.whatsapp.com --user-agent="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"'';
          terminal = false;
          icon = "chromium-browser";
        };
      };
    };
    programs.chromium = {
      enable = true;
      package = config.lib.nixGL.wrap pkgs.ungoogled-chromium;
      extensions = [
        { id = "dbepggeogbaibhgnhhndojpepiihcmeb"; } # vimium
        { id = "oboonakemofpalcgghocfoadofidjkkk"; } # keepassxc-browser
        { id = "bkkmolkhemgaeaeggcmfbghljjjoofoh"; } # catppuccin mocha
        { id = "cimiefiiaegbelhefglklhhakcgmhkai"; } # plasma integration
      ];
      nativeMessagingHosts = [ pkgs.keepassxc ];
      # Optional: Wayland & hardware acceleration flags
      commandLineArgs = [
        "--ozone-platform-hint=auto"
      ];
    };
  };
}
