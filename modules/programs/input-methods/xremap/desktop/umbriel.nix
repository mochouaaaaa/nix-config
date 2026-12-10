{
  den.aspects.programs.input-methods.xremap.umbriel.homeManager =
    { lib, ... }:
    {
      services.xremap.withWlroots = lib.mkForce true;
    };
}
