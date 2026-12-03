{
  config,
  pkgs,
  lib,
  username,
  saepfigsDirectory,
  ...
}:
let
  editor = import ./nvim/plugins.nix { inherit pkgs; };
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
      example = "/home/${username}/${saepfigsDirectory}";
      description = ''
        Absolute path to a checkout of this flake whose `nvim/` config is loaded
        live. When set, the config is not baked into the package: a symlink into
        `~/.local/share/nvim/site/pack/figs/start/nvim` points at the checkout,
        so you can edit `init.lua`, `lua/` and `snippets/` and see the changes on
        the next launch without rebuilding. Leave empty to bake the config in.
      '';
    };
  };

  config =
    let
      cfg = config.saepNvim;
      live = cfg.liveRepoPath != "";

      pkg = import ./nvim/exe.nix {
        inherit pkgs lib;
        inherit (editor) plugins extraPackages;
        # When a live checkout is configured the config is loaded from there (via
        # the pack symlink below) instead of being baked in, so nothing ships twice.
        configDir = if live then null else ./nvim;
        inherit (cfg) name;
        viAlias = true;
        vimAlias = true;
      };
    in
    {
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

      # A `pack/*/start` symlink is the out-of-store hook that still sources
      # `after/plugin/*.lua` (a plain runtimepath entry would not). Gate the
      # whole option, not just `.source`: otherwise the dataFile is registered
      # with no source on hosts that bake the config (live = false).
      xdg.dataFile."nvim/site/pack/figs/start/nvim" = lib.mkIf live {
        source = config.lib.file.mkOutOfStoreSymlink (cfg.liveRepoPath + "/nvim");
      };
    };
}
