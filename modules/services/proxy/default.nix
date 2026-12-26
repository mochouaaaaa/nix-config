{ den, ... }:
{
  den.aspects.services.proxy.selected = den.lib.mkSelector {
    path = "services.proxy";
  };
}
