{ den, ... }:
{
  includes = with den.aspects; [

    linux
    desktop-niri

    agenix
    preservation
    fhs

    # ===============dev languages and tools===================
    (agents { disabled = [ ]; })

    (services-dns { enabled = [ "mosdns" ]; })
    (services-proxy { enabled = [ "dae-mihomo" ]; })
    (virtualisations {
      enabled = [
        "podman"
        "qemu"
      ];
    })

    (services { disabled = [ ]; })

    # ================hardware configuration ==================
    (hardware { disabled = [ ]; })

    # ================security configuration ==================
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
