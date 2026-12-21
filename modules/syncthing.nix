{
  flake.modules.nixos.syncthing = {
    networking.firewall = {
      allowedTCPPorts = [
        8384
        22000
      ];
      allowedUDPPorts = [
        22000
        21027
      ];
    };
  };

  flake.modules.homeManager.syncthing = {
    services.syncthing.enable = true;
  };
}
