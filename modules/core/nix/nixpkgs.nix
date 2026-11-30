{ den, ... }:
let
  config = {
    allowBroken = true;
    allowUnfree = true;
  };
in
{
  den.schema.host.includes = [ den.aspects.nixpkgs ];

  den.aspects.nixpkgs = {
    os.nixpkgs = { inherit config; };

    homeManager =
      { lib, osConfig, ... }:
      lib.optionalAttrs (osConfig == null || !osConfig.home-manager.useGlobalPkgs) {
        nixpkgs = { inherit config; };
      };
  };
}
