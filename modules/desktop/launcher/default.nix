{ den, ... }:
{
  den.aspects.desktop.launcher.selected = den.lib.mkSelector {
    path = "desktop.launcher";
  };
}
