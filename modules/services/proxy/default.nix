{ den, ... }:
{
  den.aspects = {

    services.proxy.selected =
      {
        enabled ? [ ],
        ...
      }:
      {
        includes = map (proxy: den.aspects.services.proxy.${proxy}) enabled;
      };

  };
}
