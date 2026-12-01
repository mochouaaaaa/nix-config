{
  den.aspects = {
    services.provides.samba = { user }: {

      persistHome.directories = [ "Share/" ];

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
    };

  };
}
