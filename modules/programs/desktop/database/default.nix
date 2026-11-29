{ den, ... }:
{
  den.aspects = {
    desktop-database-cli = { databases }: {
      includes = [
        den.aspects.database._.clients
      ]
      ++ map (database: den.aspects.database._.${database}) databases;
      nixos = _: { };
      darwin = _: { };
      homeManager = _: { };
    };
  };
}
