{ den, ... }: {

  den.aspects.programs.input-methods.xremap.includes = [
    (den.lib.policy.when (
      { hasAspect, ... }: hasAspect den.aspects.desktop.sessions.umbriel
    ) den.aspects.programs.input-methods.xremap.umbriel)
  ];

  den.aspects.programs.input-methods.xremap.umbriel.homeManager =
    { lib, ... }:
    {
      services.xremap.withWlroots = lib.mkForce true;
    };
}
