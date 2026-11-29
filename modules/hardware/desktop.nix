{ den, ... }: {
  den.aspects.hardware.desktop = { user, ... }: {
    includes = [
      den.aspects.hardware._.bluetooth
      den.aspects.hardware._.audio
    ];
    users.groups.uinput = { };
    users.users.${user.userName}.extraGroups = [
      "input"
      "uinput"
      "video"
    ];
    nixos.boot.kernelModules = [ "hid_multitouch" ];
  };
}
