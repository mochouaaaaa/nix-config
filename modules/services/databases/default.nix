{ den, ... }:
{
  den.aspects.services.databases.selected = den.lib.mkSelector {
    path = "services.databases";
  };
}
