{
  inputs,
  platform,
  lib,
  ...
}:
{
  options.flake.lib = lib.mkOption {
    type = lib.types.lazyAttrsOf (lib.types.uniq lib.types.raw);
    default = { };
    description = "Project metadata and functions exported by the flake.";
  };

  config = {
    systems =
      if platform == "darwin" then
        [
          "x86_64-darwin"
          "aarch64-darwin"
        ]
      else
        [
          "x86_64-linux"
          "aarch64-linux"
        ];

    # Keep flake-parts' third-party modules on the matching package set.
    # Project packages, apps, checks and devShells are emitted by Den directly.
    perSystem =
      { system, ... }:
      {
        _module.args.pkgs =
          import (if system == "x86_64-darwin" then inputs.nixpkgs-darwin else inputs.nixpkgs)
            {
              inherit system;
              config.allowUnfree = true;
            };
      };
  };
}
