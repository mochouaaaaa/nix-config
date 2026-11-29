{ den, lib, ... }:
let
  allAgents = builtins.attrNames den.aspects.agents._;
in
{

  den.aspects.agents =
    {
      disabled ? [ ],
      ...
    }:
    {
      includes = map (h: den.aspects.agents._.${h}) (lib.subtractLists disabled allAgents);
    };

}
