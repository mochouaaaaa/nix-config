{ den, ... }:
{
  den.aspects.programs.desktop.database.selected =
    {
      enabled ? [ ],
      ...
    }:
    {
      # The default group already contains the clients; never include them twice.
      includes = den.lib.selectAspects {
        path = [
          "programs"
          "desktop"
          "database"
        ];
        enabled = [ "clients" ] ++ enabled;
      };
    };
}
