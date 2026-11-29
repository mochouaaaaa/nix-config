{ den, ... }:
{
  den.aspects = {

    virtualisations =
      {
        enabled ? [ ],
        ...
      }:
      {
        includes = [ den.aspects.hardware._.kvm ] ++ map (vm: den.aspects.virtualisation._.${vm}) enabled;

        nixos = {
        };
      };

  };
}
