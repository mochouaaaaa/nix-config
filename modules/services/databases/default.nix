{ den, ... }:
{
  den.aspects = {

    services.databases.selected = { enabled, ... }: {
      includes = map (db: den.aspects.services.databases.${db}) enabled;
    };

  };
}
