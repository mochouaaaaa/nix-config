{ den, ... }:
{
  den.aspects = {

    services-proxy =
      {
        enabled ? [ ],
        ...
      }:
      {
        includes = map (proxy: den.aspects.proxy._.${proxy}) enabled;
      };

  };
}
