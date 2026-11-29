{
  den.aspects = {
    desktop.sessions.umbriel = {
      homeManager = { lib, ... }: {
        services.xremap.withWlroots = lib.mkForce true;
      };
    };
  };
}
