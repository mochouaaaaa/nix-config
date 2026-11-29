{ den, ... }: {
  den.aspects = {
    desktop-hardware = { username, ... }: {

      includes = [
        den.aspects.hardware._.bluetooth
        den.aspects.hardware._.audio
      ];

      users.groups.uinput = { };
      users.users.${username}.extraGroups = [
        "input"
        "uinput"
        "video"
      ];

      nixos.boot.kernelModules = [
        "hid_multitouch"
      ];
    };
  };
}
