{
  # System-level device rules for embedded development hardware.
  den.aspects.hardware.udev.nixos = { pkgs, ... }: {
    services.udev.packages = with pkgs; [
      platformio
      openocd
      openfpgaloader
    ];
  };
}
