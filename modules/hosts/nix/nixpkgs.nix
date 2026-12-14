{
  den,
  inputs,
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
        pinnedDarwin = channel inputs.nixpkgs-darwin;
      in
      if system == "x86_64-darwin" then
        {
          stable = pinnedDarwin;
          unstable = pinnedDarwin;
          master = pinnedDarwin;
        }
      else if lib.hasSuffix "-darwin" system then
        let
          current = channel inputs.nixpkgs;
        in
        {
          stable = current;
          unstable = current;
          master = current;
        }
      else
        {
          stable = channel inputs.nixpkgs-stable;
          unstable = channel inputs.nixpkgs-unstable;
          master = channel inputs.nixpkgs-master;
        }
    )
  ];
in
{
  # Shared with standalone homes (modules/den/default.nix).
  den.lib.nixpkgs = { inherit config common; };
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
