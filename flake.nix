{
  description = "saep's Home Manager flake";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    # nixpkgs.url = "git+file:///home/saep/git/nixpkgs";
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixgl = {
      url = "github:guibou/nixGL";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nur,
      home-manager,
      nixgl,
      catppuccin,
    }@inputs:
    let
      inherit (self) outputs;
      overlays = [
        nixgl.overlay
        nur.overlays.default
      ];
    in
    rec {
      home-manager-state-version = "26.11";
      hm = home-manager;

      mkNeovim =
        args:
        import ./nvim/exe.nix (
          {
            inherit pkgs;
            lib = nixpkgs.lib;
            plugins = (import ./nvim/plugins.nix { inherit pkgs; }).plugins;
            extraPackages = (import ./nvim/plugins.nix { inherit pkgs; }).extraPackages;
            configDir = ./nvim;
          }
          // args
        );
      mkNeovimLive = mkNeovim { configDir = null; };

      color = (import ./colors/catppuccin/mocha.nix).color;
      pkgs = import nixpkgs {
        system = "x86_64-linux";
        config = {
          allowUnfreePredicate =
            pkg:
            builtins.elem (nixpkgs.lib.getName pkg) [
              "text-case.nvim"
            ];

        };
        overlays = overlays;
      };
      hmModules = {
        common = ./common.nix;
        nvim = ./nvim.nix;
        desktop = {
          common = ./desktop/common.nix;
        };
        dev = {
          java = ./dev/java.nix;
        };
        misc = {
          syncthing = ./misc/syncthing.nix;
        };
        private = ./private.nix;
      };
      lib.mkNeovim = mkNeovim;
      packages.x86_64-linux = {
        neovim = mkNeovim { };
        neovim-live = mkNeovimLive;
      };
      nixosConfigurations = {
        magma = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs outputs overlays;
          };
          modules =
            let
              username = "saep";
              saepfigsDirectory = "git/${username}/figs";
            in
            [
              ./nixos/magma/configuration.nix
              catppuccin.nixosModules.catppuccin
              home-manager.nixosModules.home-manager
              {
                home-manager.useGlobalPkgs = true;
                home-manager.users.saep = {
                  home.username = username;
                  home.homeDirectory = "/home/${username}";
                  home.stateVersion = home-manager-state-version;
                  imports = with hmModules; [
                    catppuccin.homeModules.catppuccin
                    common
                    desktop.common
                    dev.java
                    nvim
                    private
                    misc.syncthing
                  ];
                  saepNvim.liveRepoPath = "/home/${username}/${saepfigsDirectory}";
                };
                home-manager.extraSpecialArgs = {
                  inherit username saepfigsDirectory;
                  stateVersion = home-manager-state-version;
                  color = color;
                  isNixos = true;
                };
              }
            ];
        };
      };
    };
}
