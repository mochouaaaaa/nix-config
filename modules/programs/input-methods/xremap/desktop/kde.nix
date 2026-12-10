{
  den.aspects.programs.input-methods.xremap.kde.homeManager =
    { lib, ... }:
    {
      services.xremap.withKDE = lib.mkForce true;
    };
}
