{ den, ... }:
{
  den.aspects.programs.desktop.database =
    {
      databases ? [ ],
      ...
    }:
    {
      includes = [
        den.aspects.database._.clients
      ]
      ++ map (database: den.aspects.database._.${database}) databases;
      nixos = _: { };
      darwin = _: { };
      homeManager = _: { };
    };
}
