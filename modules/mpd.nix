{
  flake.modules.homeManager.mpd = { config, pkgs, ... }: {
    home.packages = [ pkgs.mpc ];
    programs = {
      ncmpcpp = {
        enable = true;
      };
    };
    services = {
      mpd = {
        enable = true;
        musicDirectory = "${config.home.homeDirectory}/Music";
        extraConfig = ''
          audio_output {
            type "pulse"
            name "PA"
          }
        '';
      };
      mpdris2 = {
        enable = true;
      };
    };
  };
}
