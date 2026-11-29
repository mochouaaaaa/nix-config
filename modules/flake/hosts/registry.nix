{
  config,
  hostRegistry,
  inputs,
  lib,
  self,
  ...
}:

let
  configurations = import ../../../lib/host-configurations.nix {
    inherit config inputs lib self;
    registry = hostRegistry;
  };
in
{
  flake = {
    lib.hostMetadata = hostRegistry.hostMetadata;
    inherit (configurations)
      nixosConfigurations
      darwinConfigurations
      homeConfigurations
      ;
  };
}
