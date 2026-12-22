{
  flake.modules.homeManager.lazygit =
    { pkgs, ... }:

    let
      patchedLazygit = pkgs.lazygit.overrideAttrs (oldAttrs: {
        patches = (oldAttrs.patches or [ ]) ++ [
          ../patches/lazygit-scroll-partial-pages.patch
        ];
      });
    in
    {
      programs.lazygit = {
        enable = true;
        package = patchedLazygit;
        settings = {
          git = {
            autoFetch = false;
          };
          gui = {
            scrollHeight = 0.5;
            nerdFontsVersion = "3";
          };
          os = {
            editPreset = "nvim-remote";
          };
          update = {
            method = "never";
          };
        };
      };
    };
}
