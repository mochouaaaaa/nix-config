{ den, ... }:
{
  den.aspects.desktop.display-managers.selected = den.lib.mkSelector {
    path = "desktop.display-managers";
  };
}
