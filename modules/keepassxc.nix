{
  flake.modules.homeManager.keepassxc = {
    xdg.autostart.enable = true;
    programs.keepassxc = {
      enable = true;
      autostart = true;
      settings = {
        General = {
          MinimizeOnCopy = true;
          MinimizeOnOpenUrl = true;
        };
        FdoSecrets = {
          Enabled = true;
        };
        Browser = {
          Enabled = true;
          UpdateBinaryPath = false; # Prevents KeePassXC from complaining about read-only manifests
        };
        GUI = {
          ApplicationTheme = "classic";
          MinimizeOnClose = true;
          MinimizeToTray = true;
          ShowTrayIcon = true;
          MinimizeOnStartup = true;
        };
        SSHAgent = {
          Enabled = true;
        };
      };
    };
  };
}
