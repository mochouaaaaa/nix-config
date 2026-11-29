{ den, lib, ... }:
let
  allSecurity = builtins.attrNames den.aspects.security._;
in
{

  den.aspects.security =
    {
      disabled ? [ ],
      ...
    }:
    {
      includes = map (h: den.aspects.security._.${h}) (lib.subtractLists disabled allSecurity);
    };

}
