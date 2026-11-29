{ den, ... }:
{
  includes = with den.aspects; [
    linux
    profiles.desktop.full
    profiles.desktop.sessions.niri
    profiles.workstation.development

    agenix
    preservation
    fhs

    (agents { disabled = [ ]; })
    (services-dns { enabled = [ "mosdns" ]; })
    (services-proxy { enabled = [ "dae-mihomo" ]; })
    (virtualisations {
      enabled = [ "podman" "qemu" ];
    })
    (services { disabled = [ ]; })
    (hardware { disabled = [ ]; })
    (security { disabled = [ ]; })
  ];

  nixos = { hostName, system, ... }: {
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
    networking.hostName = hostName;
    nixpkgs.hostPlatform = system;
  };
}
