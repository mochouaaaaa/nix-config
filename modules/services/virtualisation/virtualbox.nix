{
  den.aspects.services.virtualisation.provides.virtualbox.includes = [
    ({ user }: {
      nixos = _: {
        users.users.${user.userName}.extraGroups = [ "vboxusers" ];

        virtualisation.virtualbox.host = {
          enable = true;
          enableExtensionPack = true; # 需要 USB 直通/VRDP 时开；注意 Oracle 专有许可
        };
      };
    })
  ];
}
