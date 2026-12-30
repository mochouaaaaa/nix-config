{ den, ... }: {
  den.aspects.hardware.desktop = {
    includes = [
      den.aspects.hardware.bluetooth
      den.aspects.hardware.audio
    ];

    nixos.boot.kernelModules = [ "hid_multitouch" ];
  };
}
