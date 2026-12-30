{ den, ... }:
{
  den.aspects.services.dns.selected = den.lib.mkSelector {
    path = "services.dns";
  };
}
