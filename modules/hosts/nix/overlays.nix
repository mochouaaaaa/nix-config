{ inputs, ... }:
let
  lib = inputs.nixpkgs.lib;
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
        pinnedDarwin = channel inputs.nixpkgs-darwin;
      in
      if system == "x86_64-darwin" then
        {
          stable = pinnedDarwin;
          unstable = pinnedDarwin;
          master = pinnedDarwin;
        }
      else
        {
          stable = channel inputs.nixpkgs-stable;
          unstable = channel inputs.nixpkgs-unstable;
          master = channel inputs.nixpkgs-master;
        }
    )
    (_final: prev: {
      nodejs = prev.nodejs_24;
      nodejs_22 = prev.nodejs_24;
      inherit (prev) nodejs_24;
    })
  ];
in
{
  den.aspects.nixpkgs = {
    nixos.nixpkgs.overlays = [
      (lib.composeManyExtensions [
        common
        (import ../../../pkgs/lix.nix)
      ])
    ];
    os.home-manager.sharedModules = [
      (
        { lib, osConfig, ... }:
        lib.optionalAttrs (!osConfig.home-manager.useGlobalPkgs) {
          nixpkgs.overlays = [ common ];
        }
      )
    ];
    darwin.nixpkgs.overlays = [ common ];

    homeManager =
      { lib, osConfig, ... }:
      lib.optionalAttrs (osConfig == null || !osConfig.home-manager.useGlobalPkgs) {
        nixpkgs.overlays = [ common ];
      };
  };
}
