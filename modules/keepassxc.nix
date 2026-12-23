{ config, ... }:
let
  inherit (config.saep) secureLocation;
in
{
  flake.modules.homeManager.keepassxc = {
    xdg.autostart.enable = true;
    programs.keepassxc = {
      enable = true;
      autostart = true;
      settings = {
        General = {
          HideWindowOnCopy = true;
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
        Security = {
          LockDatabaseIdle = !secureLocation;
          LockDatabaseScreenLock = true;
          QuickUnlock = false;
        };
        SSHAgent = {
          Enabled = true;
        };
      };
    };
  };
}
