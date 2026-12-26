{ den, ... }:
{
  den.aspects.programs.input-methods.xremap.includes = [
    (den.lib.policy.when (
      { hasAspect, ... }: hasAspect den.aspects.desktop.sessions.kde
    ) den.aspects.programs.input-methods.xremap.kde)
  ];

  den.aspects.programs.input-methods.xremap.kde.homeManager =
    { lib, ... }:
    {
      services.xremap.withKDE = lib.mkForce true;
    };
}
