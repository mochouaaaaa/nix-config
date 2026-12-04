{ den, ... }:
{
  den.aspects = {

    services.proxy.configured =
      {
        enabled ? [ ],
        ...
      }:
      {
        includes = map (proxy: den.aspects.services.proxy.provides.${proxy}) enabled;
      };

  };
}
