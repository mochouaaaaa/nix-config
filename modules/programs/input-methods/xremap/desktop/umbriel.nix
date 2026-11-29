{
  den.aspects = {
    desktop-umbriel = {
      homeManager = { lib, ... }: {
        services.xremap.withWlroots = lib.mkForce true;
      };
    };
  };
}
