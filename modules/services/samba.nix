_: {
  den.aspects = {
    services.samba = {

      provides.to-users = {
        persistHome.directories = [ "Share/" ];
      };

      nixos =
        {
          pkgs,
          host,
          config,
          ...
        }:
        {
          services.samba = {
            enable = true;
            openFirewall = true;
            package = pkgs.samba;
            settings = {
              global = {
                workgroup = "WORKGROUP";
                "server string" = "smb server share";
                "netbios name" = "smbnix";
                security = "user";
              };
            }
            // {
              Share = {
                path = "${config.users.users.${host.primaryUser}.home}/Share";
                browseable = "yes";
                "read only" = "no";
                "guest ok" = "no";
                "valid users" = host.primaryUser;
                "create mask" = "0644";
                "directory mask" = "0755";
                "force user" = host.primaryUser;
                "force group" = config.users.users.${host.primaryUser}.group;
              };
            };
          };

          services.samba-wsdd = {
            enable = true;
            openFirewall = true;
          };

        };
    };

  };
}
