{

  den.aspects.desktop-programs.provides.remote.provides.remmina.homeManager = {
    services.remmina = {
      enable = true;
      systemdService = {
        enable = false;
      };
    };
  };

  den.aspects.preservation.includes = [
    ({ user }: {
      nixos =
        {
          lib,
          config,
          ...
        }:
        {
          profiles.preservation.users.${user.userName}.directories =
            lib.optionals config.home-manager.users.${user.userName}.services.remmina.enable
              [
                # ======================================
                # Remote
                # ======================================
                ".config/remmina"
                ".local/share/remmina"
              ];
        };
    })
  ];

}
