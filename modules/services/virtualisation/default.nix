{ den, ... }:
{
  den.aspects = {

    services.virtualisation.selected =
      {
        enabled ? [ ],
        ...
      }:
      {
        includes = map (vm: den.aspects.services.virtualisation.${vm}) enabled;
      };

  };
}
