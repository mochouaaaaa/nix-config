{ den, ... }:
{
  den.aspects.programs.desktop.security.selected = den.lib.mkSelector {
    path = "programs.desktop.security";
  };
}
