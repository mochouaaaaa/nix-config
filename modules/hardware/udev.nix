{
  # System-level device rules for embedded development hardware.
  den.aspects.hardware.provides.udev.nixos = { pkgs, ... }: {
    services.udev.packages = with pkgs; [
      platformio
      openocd
      openfpgaloader
    ];
  };
}
