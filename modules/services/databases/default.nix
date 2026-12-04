{ den, ... }:
{
  den.aspects = {

    services.databases.configured = { databases, ... }: {
      includes = map (db: den.aspects.services.databases.provides.${db}) databases;
    };

  };
}
