{ den, ... }:
{
  host.cpuVendor = "amd";

  host.settings.deploy.enable = true;

  includes = with den.aspects; [
    host.networking.iwd-networkd
    core.compat.wine
    core.boot.limine
    profiles.workstation.full

    security.agenix
    preservation
    core.compat.fhs

    agents.all
    (services.dns.selected { enabled = [ "mosdns" ]; })
    (services.proxy.selected { enabled = [ "dae-mihomo" ]; })
    (services.virtualisation.microvm {
      guest = den.hosts.x86_64-linux.microvm-test;
    })
    (services.virtualisation.selected {
      enabled = [
        "podman"
        "qemu"
      ];
    })
    profiles.server.monitoring
    (profiles.server.workloads {
      services = [
        "avahi"
        "ftp"
        "nginx"
        "ollama"
        "samba"
        "uptermd"
      ];
    })
    hardware.all
    security.all
  ];

  os.system.stateVersion = "25.05";
  homeManager.home.stateVersion = "24.11";
}
