{
  den,
  config,
  lib,
  ...
}:
{
  # Pass a registered Den guest, e.g. { guest = den.hosts.x86_64-linux.vm; }.
  den.aspects.services.virtualisation.microvm =
    {
      guest ? null,
      ...
    }:
    assert lib.assertMsg (guest != null) "microvm runner requires an explicitly registered guest";
    let
      guestConfig =
        if guest.intoAttr != [ ] then
          lib.getAttrFromPath guest.intoAttr config.flake
        else
          guest.instantiate {
            modules = [
              (den.lib.aspects.resolve guest.class (den.lib.resolveEntity "host" { host = guest; }))
              { nixpkgs.hostPlatform = guest.system; }
            ];
          };
    in
    {
      nixos =
        { host, ... }:
        assert lib.assertMsg (
          guest.class == "nixos" && guest.system == host.system && guest.name != host.name
        ) "${host.name}: MicroVM guest must be a separate NixOS host on ${host.system}";
        {
          system.build.microvmRunner = guestConfig.config.microvm.declaredRunner;
        };
    };
}
