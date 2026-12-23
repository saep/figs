{ lib, ... }:
{
  options.saep = {
    username = lib.mkOption {
      type = lib.types.str;
      default = "saep";
    };
    secureLocation = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "If the computer is in a secure enough location that some auto locking mechanisms are not very useful and mostly inconvenient.";
    };
    stateVersion = lib.mkOption {
      type = lib.types.str;
      default = "26.11";
    };
    saepfigsDir = lib.mkOption {
      type = lib.types.str;
      default = "git/saep/figs";
      description = "Path to this directory relative to $HOME";
    };
    color = lib.mkOption {
      type = lib.types.attrs;
      default = (import ./colors/catppuccin/_mocha.nix).color;
      description = ''
        Color pallete with 16 (terminal) colors that can be used to style generically.
        Since this config uses the catppuccin flake to style applications mostly 
        automatically, it might not make sense to pick a different default. But the
        palette still helps with programs that are not avaiable in the catppuccin 
        flake.
      '';
    };
  };
}
