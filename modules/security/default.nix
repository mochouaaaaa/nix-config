{ den, lib, ... }:
let
  allSecurity = [ "darwin" ] ++ builtins.attrNames den.aspects.security.provides;
in
{

  den.aspects.security.configured =
    {
      disabled ? [ ],
      ...
    }:
    {
      includes = map (
        name:
        if name == "darwin" then den.aspects.security.darwin else den.aspects.security.provides.${name}
      ) (lib.subtractLists disabled allSecurity);
    };

}
