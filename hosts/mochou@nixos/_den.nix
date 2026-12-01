{ den, ... }:
{
  includes = with den.aspects; [
    linux

    profiles.cli.system
    profiles.desktop.base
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
    profiles.desktop.sessions.niri
    profiles.desktop.development

    agenix
    preservation
    fhs

    (agents { disabled = [ ]; })
    (services-dns { enabled = [ "mosdns" ]; })
    (services-proxy { enabled = [ "dae-mihomo" ]; })
    (virtualisations {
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
      # containers = [ "vm" ];
    })
    (hardware { disabled = [ ]; })
    (security { disabled = [ ]; })
  ];

  os = { host, ... }: {
    networking.hostName = host.hostName;
  };

  nixos = { host, ... }: {

    profiles.hardware.kvm = {
      enable = true;
      cpuVendor = "amd";
      ignoreMsrs = true;
    };

    zramSwap = {
      enable = true;
      algorithm = "zstd";
      priority = 50;
      memoryPercent = 40;
    };

    nixpkgs.hostPlatform = host.system;
  };
}
