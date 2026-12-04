{ den, lib, ... }:
let
  allServices = builtins.attrNames den.aspects.services.provides;
in
{

  den.aspects.services.configured =
    {
      disabled ? [ ],
      ...
    }:
    {
      includes = map (name: den.aspects.services.provides.${name}) (
        lib.subtractLists disabled allServices
      );
    };

}
