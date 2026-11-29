{ inputs, ... }:

let
  mkMyLib =
    lib:
    import ../../../lib {
      inherit lib inputs;
    };

  mkClass = _: { pkgs, ... }: {
    _module.args.mylib = mkMyLib pkgs.lib;
  };
in
{

  den.aspects.core = {
    nixos = mkClass "nixos";
    darwin = mkClass "darwin";
    homeManager = mkClass "homeManager";
  };

  # NixOS
  # den.aspects.core.nixos = { pkgs, ... }: {
  #   _module.args.mylib = mkMyLib pkgs.lib;
  # };
  #
  # # Darwin
  # den.aspects.core.darwin = { pkgs, ... }: {
  #   _module.args.mylib = mkMyLib pkgs.lib;
  # };
  #
  # # Home Manager
  # den.aspects.core.homeManager = { pkgs, ... }: {
  #   _module.args.mylib = mkMyLib pkgs.lib;
  # };
}
