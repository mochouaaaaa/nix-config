{ den, ... }:
{
  host.settings.deploy.enable = true;

  includes = with den.aspects; [
    (profiles.workstation.full {
      desktop = {
        session = "umbriel";
        applications = {
          desktop-shell = "noctalia";
          launcher = "vicinae";
        };
        displays = [
          {
            name = "DP-1";
            mode = "3840x2160@60";
            scale = 1.5;
          }
        ];
      };
    })

    security.sops
    preservation
    core.compat.fhs

    development.codeing.codex
    (services.proxy.selected { enabled = [ "dae-mihomo" ]; })
    profiles.server.monitoring
    (profiles.server.workloads {
      services = [
        "ollama"
        "samba"
      ];
      virtualisation = [
        "podman"
        "qemu"
      ];
    })
    hardware.cpu.amd
    hardware.gpu.amd
  ];

  nixos.system.stateVersion = "25.05";
  homeManager.home.stateVersion = "24.11";
}
