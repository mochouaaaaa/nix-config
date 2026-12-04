{ den, ... }: {
  den.aspects.hardware.desktop = { user }: {
    includes = [
      den.aspects.hardware._.bluetooth
      den.aspects.hardware._.audio
    ];

    nixos = {
      users.groups.uinput = { };
      users.users.${user.userName}.extraGroups = [
        "input"
        "uinput"
        "video"
      ];

      services.udev.extraRules = ''
        KERNEL=="uinput", GROUP="input", TAG+="uaccess"
      '';
      boot.kernelModules = [ "hid_multitouch" ];
    };
  };
}
