{ config, ... }:
let
  inherit (config.saep) saepfigsDir;
in
{
  flake.modules.homeManager.common = { config, pkgs, ... }: {
    xdg = {
      configFile."nushell/keybindings.nu".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/${saepfigsDir}/nushell/keybindings.nu";
    };

    home.packages = with pkgs; [
      nu_scripts
    ];

    programs.nushell =
      let
        editor = "${config.home.homeDirectory}/.nix-profile/bin/nvim";
      in
      {
        enable = true;
        loadSessionVariables = true;
        environmentVariables = {
          EDITOR = editor;
          VISUAL = editor;
          MANPAGER = "${editor} +Man!";
          FLAKE_PATH = "${saepfigsDir}";
          # These are set by nixgl and shouldn't be inside a shell session
          LD_LIBRARY_PATH = null;
        };
        configFile.source = ../../nushell/config.nu;
        extraConfig = ''
          source ${pkgs.nu_scripts}/share/nu_scripts/themes/nu-themes/catppuccin-mocha.nu
          source ${
            pkgs.runCommand "carapace-nushell-config.nu" { } ''
              ${pkgs.carapace}/bin/carapace _carapace nushell | sed 's|"/homeless-shelter|$"($env.HOME)|g' | sed 's|get -i |get --optional |g' >> "$out"
            ''
          }
        '';
        shellAliases = {
          c = "docker compose";
          d = "docker";
          e = "${editor}";
          k = "kubectl";
        };
      };
  };
}
