{
  den.aspects.services.virtualisation.virtualbox = {
    desktop-window-settings = [
      {
        id = "VirtualBox";
        floating = true;
      }
    ];

    includes = [
      ({ user, ... }: {
        nixos.users.users.${user.userName} = {
          extraGroups = [ "vboxusers" ];
        };
      })
    ];
    nixos.virtualisation.virtualbox.host = {
      enable = true;
      enableExtensionPack = true;
    };
  };
}
