{ den, ... }:
{
  den.aspects = {

    databases = { databases, ... }: {
      includes = map (db: den.aspects.databases._.${db}) databases;
    };

  };
}
