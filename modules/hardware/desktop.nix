{ den, ... }: {
  den.aspects.hardware.desktop = {
    includes = [
      ({ user, ... }: {
        nixos.users.users.${user.userName} = {
          extraGroups = [
            "input"
            "uinput"
            "video"
          ];
        };
      })
      den.aspects.hardware.bluetooth
      den.aspects.hardware.audio
    ];

    nixos = {
      users.groups.uinput = { };

      services.udev.extraRules = ''
        KERNEL=="uinput", GROUP="input", TAG+="uaccess"
      '';
      boot.kernelModules = [ "hid_multitouch" ];
    };
  };
}
