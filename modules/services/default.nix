{ den, lib, ... }:
let
  allServices = builtins.attrNames den.aspects.services._;
in
{

  den.aspects.services =
    {
      disabled ? [ ],
      ...
    }:
    {
      includes = map (h: den.aspects.services._.${h}) (lib.subtractLists disabled allServices);
    };

}
