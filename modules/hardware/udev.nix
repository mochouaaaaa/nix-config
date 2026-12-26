{
  # System-level device rules for embedded development hardware.
  den.default.nixos = { pkgs, ... }: {
    services.udev.packages = with pkgs; [
      platformio
      openocd
      openfpgaloader
    ];
  };
}
