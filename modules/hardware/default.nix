{ den, lib, ... }:
let
  allHardwares = builtins.attrNames den.aspects.hardware._;
in
{
  den.aspects = {

    den.aspects.hardwares =
      {
        disabled ? [ ],
        ...
      }:
      {
        includes = map (h: den.aspects.hardware._.${h}) (lib.subtractLists disabled allHardwares);
      };

  };
}
