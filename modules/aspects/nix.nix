{ den, lib, ... }:
let
  nixClass =
    { aspect-chain, ... }:
    den.batteries.forward {
      each = [
        "nixos"
        "darwin"
        "homeManager"
      ];
      fromClass = _: "nix";
      intoClass = lib.id;
      intoPath = _: [
        "nix"
        "settings"
      ];
      fromAspect = _: lib.head aspect-chain;
      adaptArgs = lib.id;
    };

in
{
  den.aspects.nix-class = nixClass;
  den.schema.user.includes = [ den.aspects.nix-class ];
}
