{
  den.aspects.services.virtualisation.virtualbox = {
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
