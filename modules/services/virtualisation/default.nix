{ den, ... }:
{
  den.aspects = {

    services.virtualisation.configured =
      {
        enabled ? [ ],
        ...
      }:
      {
        includes = map (vm: den.aspects.services.virtualisation.provides.${vm}) enabled;

        nixos = {
        };
      };

  };
}
