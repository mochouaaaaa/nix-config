{ den, ... }:
{
  den.aspects.programs.desktop.database.selected =
    {
      enabled ? [ ],
      ...
    }:
    {
      includes = [
        den.aspects.programs.desktop.database.clients
      ]
      ++ map (database: den.aspects.programs.desktop.database.${database}) enabled;
    };
}
