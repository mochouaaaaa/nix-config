{ den, ... }:
{
  includes = with den.aspects; [
    linux
    core
    core.boot.provides.limine

    profiles.cli.system
    (profiles.desktop.apps.selected {
      enabled = [
        "inputs"
        "browsers"
        "communication"
        "office"
        "notes"
        "media"
        "audio"
        "gaming"
        "remote"
        "email"
        "api-clients"
        "database"
        # "flatpak"
      ];
    })

    profiles.desktop.base
    profiles.desktop.sessions.niri
    profiles.desktop.development

    agenix
    preservation
    core.compat.provides.fhs

    (agents { disabled = [ ]; })
    (services.dns.configured { enabled = [ "mosdns" ]; })
    (services.proxy.configured { enabled = [ "dae-mihomo" ]; })
    (services.virtualisation.configured {
      enabled = [
        "microvm"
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
      containers = [ "microvm" ];
    })
    (hardware { disabled = [ ]; })
    (security.configured { disabled = [ ]; })
  ];

  nixos = { host, ... }: {
    zramSwap = {
      enable = true;
      algorithm = "zstd";
      priority = 50;
      memoryPercent = 40;
    };

    nixpkgs.hostPlatform = host.system;
  };
}
