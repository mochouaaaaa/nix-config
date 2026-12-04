{ inputs, ... }:
{
  den.aspects.services.virtualisation.provides.microvm = _: {
    nixos =
      { self, ... }:
      {
        imports = [ inputs.microvm.nixosModules.host ];

        microvm.vms.microvm-test = {
          autostart = true;
          evaluatedConfig = self.nixosConfigurations."mochou@microvm-test";
        };
      };
  };
}
