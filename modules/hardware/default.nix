{ den, lib, ... }:
let
  allHardwares = builtins.attrNames den.aspects.hardware._;
in
{
  den.aspects.hardware =
    {
      disabled ? [ ],
      ...
    }:
    {
      includes = map
        (name: den.aspects.hardware._.${name})
        (lib.subtractLists disabled allHardwares);
    };
}
