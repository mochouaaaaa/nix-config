{
  den.aspects.services.databases.provides.mongodb = {
    nixos = {
      services.mongodb = {
        enable = true;
      };
    };
  };
}
