{
  den,
  inputs,
  inputsFor,
  lib,
  ...
}:
let
  config = {
    allowBroken = false;
    allowUnfree = true;
  };

  common = lib.composeManyExtensions [
    inputs.nur.overlays.default
    inputs.vscode-extensions.overlays.default
    (
      final: prev:
      let
        system = prev.stdenv.hostPlatform.system;
        channel =
          input:
          import input {
            inherit system;
            # nixpkgs releases can have incompatible internal config defaults.
            config = {
              inherit (final.config) allowBroken allowUnfree;
              permittedInsecurePackages = final.config.permittedInsecurePackages or [ ];
            };
          };
        current = channel (inputsFor system).nixpkgs;
      in
      {
        stable = if lib.hasSuffix "-darwin" system then current else channel inputs.nixpkgs-stable;
        unstable = current;
      }
    )
  ];
in
{
  den.schema.host.includes = [ den.aspects.nixpkgs ];

  den.aspects.nixpkgs = {
    os.nixpkgs = { inherit config; };

    nixos =
      { host, ... }:
      {
        nixpkgs.hostPlatform = host.system;
        nixpkgs.overlays = [
          (lib.composeManyExtensions [
            common
            (import ../../../pkgs/lix.nix)
          ])
        ];
      };

    darwin.nixpkgs.overlays = [ common ];

    homeManager =
      { lib, osConfig, ... }:
      lib.optionalAttrs (!(osConfig.home-manager.useGlobalPkgs or false)) {
        nixpkgs = {
          inherit config;
          overlays = [ common ];
        };
      };
  };
}
