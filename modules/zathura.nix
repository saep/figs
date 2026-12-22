{
  flake.modules.homeManager.zathura = {
    programs.zathura = {
      enable = true;
      options = {
        # Start with dark mode (recolor) enabled by default; toggle anytime with <C-r>
        recolor = true;
        recolor-keephue = true; # Preserves image/diagram colors instead of inverting them
        selection-clipboard = "clipboard";
      };
    };

    catppuccin.zathura = {
      enable = true;
    };

    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "application/pdf" = [ "org.pwmt.zathura.desktop" ];
      };
    };
  };
}
