{
  config,
  ...
}:
let
  hmModules = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.common =
    {
      pkgs,
      ...
    }:
    {
      imports = [
        hmModules.lazygit
        hmModules.nushell
      ];

      fonts.fontconfig.enable = true;

      home.packages = with pkgs; [
        age # encrypt things with SSH-Keys
        ast-grep # grep for source code
        borgbackup
        curl
        dust # similar to du
        duckdb
        erdtree # tree
        gnumake
        graphviz
        hyperfine # similar to time

        inotify-tools
        isa-l # igzip is a really fast gzip
        yq-go
        mprocs # tmux-esque for long running processes
        sqlite
        trash-cli
        tokei # similar to cloc (count lines of code)
        wakeonlan
        unzip
        zip

        html-tidy
      ];

      home.shellAliases = {
        ".." = "cd ..";
        "..." = "cd ../..";
        "...." = "cd ../../..";
        dc = "docker-compose";
      };

      home.file.".ghci".source = ../../dev/ghci;

      xdg = {
        configFile."nix/nix.conf".text = ''
          experimental-features = nix-command flakes
        '';

        systemDirs = {
          data = [
            "/usr/local/share"
            "/usr/share"
          ];
        };
      };

      # Let Home Manager install and manage itself.
      programs.home-manager.enable = true;
    };
}
