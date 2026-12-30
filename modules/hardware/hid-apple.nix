{
  den.default.nixos = {
    boot.kernelModules = [
      "hid_apple"
      "hid_magicmouse"
    ];
  };
}
