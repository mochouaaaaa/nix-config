{ den, ... }:
{
  den.aspects.programs.input-methods.selected = den.lib.mkSelector {
    path = "programs.input-methods";
  };
}
