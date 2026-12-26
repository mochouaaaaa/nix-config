{
  inputs,
  lib,
  ...
}:
let
  # Keep Intel Macs on the matching 26.05 releases of all three inputs.
  inputsFor =
    system:
    if system == "x86_64-darwin" then
      inputs
      // {
        nixpkgs = inputs.nixpkgs-darwin;
        darwin = inputs.nix-darwin;
        home-manager = inputs.home-manager-darwin;
      }
    else
      inputs;
in
{
  options.flake.lib = lib.mkOption {
    type = lib.types.lazyAttrsOf (lib.types.uniq lib.types.raw);
    default = { };
    description = "Project metadata and functions exported by the flake.";
  };

  config = {
    _module.args = { inherit inputsFor; };

    # Keep flake-parts' third-party modules on the matching package set.
    # Project packages, apps, checks and devShells are emitted by Den directly.
    perSystem =
      { system, ... }:
      {
        _module.args.pkgs = import (inputsFor system).nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
      };
  };
}
