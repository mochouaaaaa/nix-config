{ den, ... }:
{
  den.aspects.programs.desktop.database.configured =
    {
      databases ? [ ],
      ...
    }:
    {
      includes = [
        den.aspects.programs.desktop.database.provides.clients
      ]
      ++ map (database: den.aspects.programs.desktop.database.provides.${database}) databases;
      nixos = _: { };
      darwin = _: { };
      homeManager = _: { };
    };
}
