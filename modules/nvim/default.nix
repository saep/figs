{ config, ... }:
let
  inherit (config.saep) saepfigsDir;
  hmModules = config.flake.modules.homeManager;

  # Shared builder used by both flake packages and Home Manager
  mkNeovim =
    {
      pkgs,
      lib,
      configDir ? ../../nvim,
      name ? "nvim",
      viAlias ? false,
      vimAlias ? false,
    }:
    let
      editor = import ./_plugins.nix { inherit pkgs; };
    in
    import ./_exe.nix {
      inherit
        pkgs
        lib
        configDir
        name
        viAlias
        vimAlias
        ;
      inherit (editor) plugins extraPackages;
    };
in
{
  # Expose standalone packages on the flake (`nix build .#neovim` / `.#neovim-live`)
  perSystem =
    { pkgs, lib, ... }:
    {
      packages = {
        neovim = mkNeovim { inherit pkgs lib; };
        neovim-live = mkNeovim {
          inherit pkgs lib;
          configDir = null;
        };
      };
    };

  flake.modules.homeManager.nvim =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      cfg = config.saepNvim;
      live = cfg.liveRepoPath != "";

      pkg = mkNeovim {
        inherit pkgs lib;
        inherit (cfg) name;
        configDir = if live then null else ../nvim;
        viAlias = true;
        vimAlias = true;
      };
    in
    {
      options.saepNvim = {
        name = lib.mkOption {
          type = lib.types.str;
          default = "nvim";
          description = ''
            Name of the editor executable (an extra symlink next to `nvim`) and of
            the resulting package. Also used for `EDITOR`/`VISUAL`.
          '';
        };

        liveRepoPath = lib.mkOption {
          type = lib.types.str;
          default = "";
          example = lib.literalExpression ''"${config.home.homeDirectory}/${saepfigsDir}"'';
          description = ''
            Absolute path to a checkout of this flake whose `nvim/` config is loaded
            live. When set, the config is not baked into the package: a symlink into
            `~/.local/share/nvim/site/pack/figs/start/nvim` points at the checkout,
            so you can edit `init.lua`, `lua/` and `snippets/` and see the changes on
            the next launch without rebuilding. Leave empty to bake the config in.
          '';
        };
      };

      imports = [
        hmModules.lazygit # snacks uses it
      ];

      config = {
        catppuccin.nvim.enable = false; # incompatible with how I configure neovim

        xdg.configFile."vale/.vale.ini".text = ''
          MinAlertLevel = suggestion

          Packages = Google, write-good

          [*.{md,rst}]
          BasedOnStyles = Vale, Google, write-good
        '';

        home.packages = [ pkg ];

        home.sessionVariables = {
          EDITOR = cfg.name;
          VISUAL = cfg.name;
        };

        home.shellAliases = {
          vimdiff = "${cfg.name} -d";
        };

        xdg = {
          mimeApps = {
            enable = true;
            defaultApplications =
              let
                nvimDesktop = [ "nvim.desktop" ];
              in
              {
                "text/*" = nvimDesktop;
                "text/plain" = nvimDesktop;
                "application/json" = nvimDesktop;
              };
          };
          dataFile."nvim/site/pack/figs/start/nvim" = lib.mkIf live {
            source = config.lib.file.mkOutOfStoreSymlink (cfg.liveRepoPath + "/nvim");
          };
        };
      };
    };
}
