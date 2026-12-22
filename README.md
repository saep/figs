# saep's configs

## Installation

Configuration files managed with
[home-manager](https://github.com/nix-community/home-manager).

To build the home manager configuration for the user `saep` on the computer
`monoid`:

```bash
./config build monoid saep
```

The [config.sh](./config.sh) scripts tries to automatically detect the username
and hostname, so no arguments are required for me.

The configuration can be installed by running `result/activate` or by passing
`install` as the first paraemter to [config.sh](./config.sh).

## Neovim

The editor is built into a single package by the flake (see
[exe.nix](./modules/nvim/_exe.nix) and
[plugins.nix](./modules/nvim/_plugins.nix)): the config from `nvim/`, the plugin
set and the external tools (language servers, etc.) are baked together, so there
is no `~/.config/nvim` and nothing to symlink. The config is shipped as a
`pack/*/start` entry, which is what lets Neovim source `after/plugin/*.lua`.

```sh
nix build .#packages.x86_64-linux.neovim    # self-contained editor
```

The executable name is configurable (the package still provides `nvim`, plus
`vi`/`vim`):

```nix
saepNvim.name = "vim";   # Home Manager option
```

or, for a one-off package: `.#packages` via
`outputs.lib.mkNeovim { name = "..."; }`.

### Editing the config without rebuilding

Point the build at a working checkout instead of the baked copy. Either set the
Home Manager option to your checkout and rebuild once:

```nix
saepNvim.liveRepoPath = "/home/saep/git/saep/figs";
```

which links `~/.local/share/nvim/site/pack/figs/start/nvim` at the checkout, or
just export the override for a throwaway run against the configless build:

```sh
SAEPFIGS_NVIM_CONFIG=$PWD/nvim result/bin/nvim
```

Either way, edits to `init.lua`, `lua/` and `snippets/` take effect on the next
launch without a rebuild; only changing the plugins or external tools needs one.

# Installing/updating nixos

## Update

> nix flake update

And afterwards install.

## Install

For the host `magma` either use:

```sh
nixos-rebuild --flake .#magma switch
```

to build and switch directly or

```sh
nixos-rebuild --flake .#magma boot
```

to switch after the next reboot.
