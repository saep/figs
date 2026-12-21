# modules/hosts/magma.nix
{ inputs, config, ... }:
let
  inherit (config.saep) username stateVersion saepfigsDir;
  hmModules = config.flake.modules.homeManager;
in
{
  flake.nixosConfigurations.magma = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      ./magma/_hardware-configuration.nix
      inputs.catppuccin.nixosModules.catppuccin
      inputs.home-manager.nixosModules.home-manager
      (
        { pkgs, ... }:
        {
          nix.settings = {
            experimental-features = [
              "nix-command"
              "flakes"
            ];
            nix-path = [ "nixpkgs=${inputs.nixpkgs}" ];
          };

          nixpkgs.config.allowUnfree = true;
          nixpkgs.overlays = [
            inputs.nixgl.overlay
            inputs.nur.overlays.default
          ];

          boot = {
            kernelModules = [ "tcp_bbr" ];
            kernel.sysctl."net.ipv4.tcp_congestion_control" = "bbr";
            kernel.sysctl."net.core.default_qdisc" = "fq";
            tmp = {
              cleanOnBoot = true;
              useTmpfs = true;
            };
            loader = {
              efi.canTouchEfiVariables = true;
              grub = {
                enable = true;
                device = "nodev";
                efiSupport = true;
                enableCryptodisk = true;
              };
            };
          };

          networking.hostName = "magma";
          networking.networkmanager = {
            enable = true;
            plugins = with pkgs; [ networkmanager-openvpn ];
          };
          networking.firewall.allowedTCPPorts = [
            8384
            22000 # syncthing
          ];
          networking.firewall.allowedUDPPorts = [
            22000
            21027 # syncthing
          ];

          time.timeZone = "Europe/Berlin";
          i18n = {
            defaultLocale = "en_US.UTF-8";
            extraLocaleSettings.LC_TIME = "de_DE.UTF-8";
          };
          console = {
            font = "Lat2-Terminus16";
            useXkbConfig = true;
          };

          services = {
            earlyoom.enable = true;
            flatpak.enable = true;
            ratbagd.enable = true;
            udisks2.enable = true;
            system76-scheduler.enable = true;
            openssh.enable = true;
            printing.enable = true;
            avahi = {
              enable = true;
              nssmdns4 = true;
              openFirewall = true;
            };
            xserver = {
              enable = true;
              xkb = {
                layout = "us";
                variant = "altgr-intl";
                options = "ctrl:nocaps";
              };
            };
            displayManager = {
              plasma-login-manager.enable = true;
              defaultSession = "plasma";
              autoLogin = {
                enable = false;
                user = username;
              };
            };
            desktopManager = {
              plasma6.enable = true;
              cosmic.enable = false;
            };
            pipewire = {
              enable = true;
              pulse.enable = true;
              alsa.enable = true;
              alsa.support32Bit = true;
              wireplumber.extraConfig."99-hyperx-headroom" = {
                "monitor.alsa.rules" = [
                  {
                    matches = [ { "node.name" = "~alsa_output.*HyperX.*"; } ];
                    actions.update-props = {
                      "api.alsa.headroom" = 1024;
                      "api.alsa.period-size" = 1024;
                      "session.suspend-timeout-seconds" = 0;
                    };
                  }
                ];
              };
            };
            udev.extraRules = ''
              ACTION!="add|change", GOTO="headset_end"
              # Logitech G930 / G633 / G635 / G933 / G935
              KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="0a1f", TAG+="uaccess"
              KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="0a5c", TAG+="uaccess"
              KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="0a89", TAG+="uaccess"
              KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="0a5b", TAG+="uaccess"
              KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="0a87", TAG+="uaccess"
              KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="0ab5", TAG+="uaccess"
              LABEL="headset_end"

              # Keymapp Flashing rules for the Voyager
              SUBSYSTEMS=="usb", ATTRS{idVendor}=="3297", MODE:="0666", SYMLINK+="ignition_dfu"

              # Disable Voyager as joystick input
              SUBSYSTEM=="input", ATTRS{idVendor}=="3297", ATTRS{idProduct}=="1977", ENV{ID_INPUT_JOYSTICK}=""
            '';
          };

          xdg.portal = {
            enable = true;
            extraPortals = with pkgs; [
              xdg-desktop-portal-gtk
              kdePackages.xdg-desktop-portal-kde
            ];
          };

          security.sudo-rs = {
            enable = true;
            extraRules = [
              {
                groups = [
                  "users"
                  "libvirtd"
                ];
                commands = [
                  {
                    command = "/run/current-system/sw/bin/headsetcontrol";
                    options = [ "NOPASSWD" ];
                  }
                ];
              }
              {
                users = [ username ];
                commands = [
                  {
                    command = "/run/current-system/sw/bin/nixos-rebuild";
                    options = [ "NOPASSWD" ];
                  }
                ];
              }
            ];
          };

          catppuccin.autoEnable = true;

          hardware = {
            bluetooth = {
              enable = true;
              powerOnBoot = true;
              settings = {
                General = {
                  Experimental = true;
                  FastConnectable = true;
                };
                Policy.AutoEnable = true;
              };
            };
            keyboard.zsa.enable = true;
            steam-hardware.enable = true;
            xpadneo.enable = true;
          };

          programs = {
            kdeconnect.enable = true;
            dconf.enable = true;
            gamemode.enable = true;
            localsend.enable = true;
            steam = {
              enable = true;
              gamescopeSession.enable = true;
              package = pkgs.steam.override {
                extraLibraries =
                  pkgs: with pkgs; [
                    openssl
                    nghttp2
                    libidn2
                    rtmpdump
                    libpsl
                    curl
                    krb5
                    keyutils
                    glib
                  ];
              };
            };
            virt-manager.enable = true;
          };

          users.users.${username} = {
            isNormalUser = true;
            extraGroups = [
              "wheel"
              "docker"
            ];
            shell = pkgs.bash;
            packages = with pkgs; [
              kdePackages.kdeplasma-addons
              kdePackages.kcolorchooser
            ];
          };

          environment = {
            pathsToLink = [ "/share/bash-completion" ];
            systemPackages = with pkgs; [
              (catppuccin-kde.override { flavour = [ "mocha" ]; })
              dive
              podman-tui
              podman-compose
              headsetcontrol
              lsof
              mangohud
              piper
              usbutils
              wineWow64Packages.staging
              winetricks
              wl-clipboard
            ];
          };

          virtualisation = {
            libvirtd.enable = false;
            containers.enable = true;
            podman = {
              enable = true;
              dockerCompat = true;
              defaultNetwork.settings.dns_enabled = true;
            };
          };

          home-manager.useGlobalPkgs = true;
          home-manager.users.${username} = {
            imports = [
              inputs.catppuccin.homeModules.catppuccin
              hmModules.common
              hmModules.desktop
              hmModules.nvim
              hmModules.private
              hmModules.syncthing
            ];
            home.username = username;
            home.homeDirectory = "/home/${username}";
            home.stateVersion = stateVersion;
            saepNvim.liveRepoPath = "/home/${username}/${saepfigsDir}";
          };

          system.copySystemConfiguration = false;
          system.stateVersion = "23.05";
        }
      )
    ];
  };
}
