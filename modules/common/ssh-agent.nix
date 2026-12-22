{
  flake.modules.homeManager.common = {
    services = {
      ssh-agent.enable = true;

      gpg-agent = {
        enable = true;
        enableSshSupport = false;
      };
    };
  };
}
