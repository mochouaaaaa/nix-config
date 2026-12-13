{ den, lib, ... }: {
  den.schema.host.includes = [ den.aspects.hardware.amdgpu ];

  den.aspects.hardware.amdgpu =
    { host, ... }:
    lib.optionalAttrs (host.cpuVendor == "amd") {
      nixos = {
        hardware.amdgpu = {
          opencl.enable = lib.mkDefault true;
          initrd.enable = lib.mkDefault true;
          overdrive.enable = lib.mkDefault true;
        };
        services.xserver.videoDrivers = lib.mkDefault [ "amdgpu" ];
      };
    };

  # Keep the default collection explicit when new hardware aspects are added.
  den.aspects.hardware.all.includes = [
    den.aspects.hardware.desktop
    den.aspects.hardware.cpu-virtualisation
    den.aspects.hardware.audio
    den.aspects.hardware.bluetooth
    den.aspects.hardware.hid-apple
    den.aspects.hardware.udev
    den.aspects.hardware.uinput
    den.aspects.hardware.wifi-tuning
  ];
  den.aspects.hardware.selected = { enabled, ... }: {
    includes = map (name: den.aspects.hardware.${name}) enabled;
  };
}
