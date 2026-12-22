{
  flake.modules.homeManager.ghostty =
    {
      config,
      lib,
      pkgs,
      osConfig ? null,
      ...
    }:
    {
      programs.ghostty = {
        enable = true;
        package = config.lib.nixGL.wrap pkgs.ghostty;
        settings = {
          command = "nu";
          theme = "catppuccin-mocha";
          font-family = "Hasklug Nerd Font";
          font-size = 14;
          window-theme = "ghostty";

          mouse-scroll-multiplier = 0.25;

          keybind = [
            "ctrl+shift+minus=increase_font_size:1"
            "ctrl+,=unbind"
            "ctrl+shift+,=unbind"
          ];
          window-decoration = false;
        };
      };
      # Prevent D-Bus from launching the unwrapped systemd service on non NixOS
      xdg.desktopEntries."com.mitchellh.ghostty" = lib.mkIf (osConfig == null) {
        name = "Ghostty";
        exec = "${config.programs.ghostty.package}/bin/ghostty";
        icon = "com.mitchellh.ghostty";
        terminal = false;
        categories = [
          "System"
          "TerminalEmulator"
        ];
        settings = {
          DBusActivatable = "false";
        };
      };
    };
}
