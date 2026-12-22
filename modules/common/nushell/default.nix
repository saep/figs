{ config, ... }:
let
  inherit (config.saep) saepfigsDir;
in
{
  flake.modules.homeManager.nushell =
    {
      pkgs,
      ...
    }:
    {
      home.packages = with pkgs; [
        nu_scripts
      ];

      programs.carapace = {
        enable = true;
        enableNushellIntegration = true;
      };

      programs.nushell = {
        enable = true;
        loadSessionVariables = true;
        environmentVariables = {
          MANPAGER = "nvim +Man!";
          FLAKE_PATH = "${saepfigsDir}";
          # These are set by nixgl and shouldn't be inside a shell session
          LD_LIBRARY_PATH = null;
        };
        configFile.source = ./config.nu;
        extraConfig = ''
          source ${pkgs.nu_scripts}/share/nu_scripts/themes/nu-themes/catppuccin-mocha.nu
        '';
        shellAliases = {
          c = "docker compose";
          d = "docker";
          k = "kubectl";
        };
      };
    };
}
