# Builds a self-contained Neovim: the Lua config, the plugin set and the
# external tools are all baked into one derivation, so there is no
# `~/.config/nvim` to manage.
#
# The config is shipped as a `pack/*/start` package. That placement matters:
# it is the only runtimepath location (besides `$XDG_CONFIG_HOME/nvim`) from
# which Neovim sources `after/plugin/*.lua`, which is where this config loads
# almost everything. The top-level `init.lua` inside a pack is *not* sourced
# automatically, so `luaRcContent` below locates and loads it.
#
# For working on the config without rebuilding, see the handling of
# `SAEPFIGS_NVIM_CONFIG` below and the Home Manager `liveRepoPath` option in `nvim.nix`.
{
  pkgs,
  lib ? pkgs.lib,
  # A store path (e.g. ./nvim) with the editor config; `null` to ship none.
  configDir ? null,
  plugins ? [ ],
  extraPackages ? [ ],
  # Unique file on the config's runtimepath used to find the config root.
  configMarker ? "lua/saep/lsp.lua",
  withNodeJs ? false,
  # Name of the resulting executable (in addition to `nvim`) and package.
  name ? "nvim",
  viAlias ? false,
  vimAlias ? false,
  extraName ? "",
}:
let
  inherit (builtins) stringLength;

  inherit (pkgs) neovim-unwrapped;

  # Copy the config tree into its own store path so it can be dropped onto the
  # runtimepath as a `pack/*/start` entry. A raw source path can't be used as a
  # plugin directly (it gets coerced by importing it as a package).
  bakedConfig =
    if configDir == null then
      null
    else
      pkgs.runCommand "saepfigs-nvim-config" { } ''
        mkdir -p $out
        cp -r ${configDir}/. $out/
        chmod -R u+w $out
      '';

  # A plain list of plugin derivations plus the baked-in config directory.
  wrappedPlugins = plugins ++ lib.optionals (bakedConfig != null) [ bakedConfig ];

  # Sourced via VIMINIT by `wrapRc = true`.
  luaRcContent = ''
    -- Launch saep's Neovim config.
    --
    -- The config is expected to be reachable on the runtimepath, either as a
    -- baked-in `pack/*/start` entry or as a live override that the user linked
    -- into their own pack directory. `SAEPFIGS_NVIM_CONFIG` overrides the location
    -- at runtime for quick experiments without rebuilding anything. Point it at
    -- a checkout only for a package built *without* a baked config
    -- (`configDir = null`); otherwise the baked copy's `after/plugin` would run
    -- as well.
    local override = vim.env.SAEPFIGS_NVIM_CONFIG
    local base

    if override ~= nil and override ~= "" then
      override = override:gsub("/+$", "") .. "/"
      -- A plain runtimepath entry sources `plugin/*.lua` but *not*
      -- `after/plugin/*.lua`, so the after scripts are run by hand.
      vim.opt.rtp:prepend(override)
      base = override
      dofile(base .. "init.lua")
      for _, script in ipairs(vim.fn.glob(base .. "after/plugin/*.lua", false, true)) do
        dofile(script)
      end
    else
      local marker = [[${configMarker}]]
      local found = vim.api.nvim_get_runtime_file(marker, true)[1]
      if found ~= nil then
        base = found:sub(1, #found - ${toString (stringLength configMarker)})
        dofile(base .. "init.lua")
      end
    end
  '';

  base = pkgs.wrapNeovimUnstable neovim-unwrapped {
    inherit
      withNodeJs
      viAlias
      vimAlias
      extraName
      ;
    plugins = wrappedPlugins;
    wrapperArgs = [
      "--suffix"
      "PATH"
      ":"
      (lib.makeBinPath extraPackages)
    ];
    inherit luaRcContent;
    wrapRc = true;
    autowrapRuntimeDeps = true;
  };

  # `wrapNeovimUnstable` always emits `bin/nvim`; surface the requested
  # executable name as well while keeping the original (and any vi/vim aliases).
  renamed = pkgs.symlinkJoin {
    name = "neovim-${name}${extraName}";
    paths = [ base ];
    postBuild = lib.optionalString (name != "nvim") ''
      ln -s ${base}/bin/nvim $out/bin/${name}
    '';
    meta = (base.meta or { }) // {
      mainProgram = name;
    };
  };
in
if name == "nvim" && !viAlias && !vimAlias && extraName == "" then base else renamed
