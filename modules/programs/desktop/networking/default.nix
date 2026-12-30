{ den, ... }:
{
  den.aspects.programs.desktop.networking.selected = den.lib.mkSelector {
    path = "programs.desktop.networking";
  };
}
