{
  den.aspects.services.virtualisation.virtualbox = {
    desktop-window-settings = [
      {
        id = "VirtualBox";
        floating = true;
      }
    ];

    provides.to-users.user.extraGroups = [ "vboxusers" ];

    nixos.virtualisation.virtualbox.host = {
      enable = true;
      enableExtensionPack = true;
    };
  };
}
