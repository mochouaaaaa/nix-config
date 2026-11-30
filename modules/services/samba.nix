{
  den.aspects = {
    services.provides.samba.includes = [
      ({ user }: {
        nixos =
          {
            pkgs,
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
                Share = {
                  path = "/home/${user.userName}/Share";
                  browseable = "yes";
                  "read only" = "no";
                  "guest ok" = "no";
                  "create mask" = "0644";
                  "directory mask" = "0755";
                  "force user" = user.userName;
                  "force group" = user.userName;
                };
              };
            };

            services.samba-wsdd = {
              enable = true;
              openFirewall = true;
            };

          };
      })
    ];

    preservation.includes = [
      ({ user }: {
        nixos =
          {
            lib,
            config,
            ...
          }:
          {
            profiles.preservation.users.${user.userName}.directories =
              lib.optionals config.services.samba.enable
                [
                  "Share/"
                ];
          };
      })
    ];
  };
}
