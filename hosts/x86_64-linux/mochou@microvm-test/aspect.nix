{ den, ... }:
{
  includes = [
    den.aspects.profiles.microvm.persistent
    (den.aspects.services.dns.selected { enabled = [ "mosdns" ]; })

    (den.aspects.profiles.server.workloads {
      services = [
        "nginx"
      ];
    })
  ];

  nixos.system.stateVersion = "26.05";
  homeManager.home.stateVersion = "26.05";
}
