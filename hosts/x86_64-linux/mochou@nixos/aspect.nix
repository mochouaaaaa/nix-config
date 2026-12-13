{ den, ... }:
{
  host.cpuVendor = "amd";
  host.desktop = {
    session = "hyprland";
    displays = [
      {
        name = "DP-1";
        mode = "3840x2160@60";
        scale = 1.5;
      }
    ];
  };

  host.settings.deploy.enable = true;

  includes = with den.aspects; [
    host.networking.iwd-networkd
    profiles.workstation.full

    security.sops
    preservation
    core.compat.fhs

    development.codeing.all
    services.ollama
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
        # "avahi"
        # "ftp"
        # "nginx"
        # "ollama"
        "samba"
        # "uptermd"
      ];
    })
    hardware.all
    security.all
  ];

  os.system.stateVersion = "25.05";
  homeManager.home.stateVersion = "24.11";
}
