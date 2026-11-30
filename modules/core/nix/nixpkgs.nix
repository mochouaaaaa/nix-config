_:
let
  config = {
    allowBroken = true;
    allowUnfree = true;
  };
in
{
  den.aspects.core = {
    homeManager =
      {
        lib,
        osConfig,
        ...
      }:
      {

        config = {
          nixpkgs = lib.optionalAttrs (osConfig == null || !osConfig.home-manager.useGlobalPkgs) {
            inherit config;
          };

        };
      };

    nixos = _: {
      nixpkgs = {
        inherit config;
      };
    };

    darwin = _: {
      nixpkgs = {
        inherit config;
      };
    };

  };

}
