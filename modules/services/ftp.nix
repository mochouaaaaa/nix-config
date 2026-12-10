_:
let
  root = host: "/srv/ftp/${host.primaryUser}";
in
{
  den.aspects = {
    services.ftp = {
      persist = { host, ... }: {
        directories = [
          {
            directory = "${root host}/files";
            user = host.primaryUser;
            group = "users";
            mode = "0700";
          }
        ];
      };
      nixos =
        {
          host,
          config,
          ...
        }:
        {
          services.vsftpd = {
            enable = true;
            writeEnable = true;
            localUsers = true;
            userlistEnable = true;
            userlist = [ host.primaryUser ];
            localRoot = "/srv/ftp/$USER";
            chrootlocalUser = true;
            allowWriteableChroot = false;
            extraConfig = ''
              user_sub_token=$USER
              pasv_enable=YES
              pasv_min_port=51000
              pasv_max_port=51999
            '';
          };

          systemd.tmpfiles.settings.ftp = {
            ${root host}.d = {
              user = "root";
              group = "root";
              mode = "0555";
            };
            "${root host}/files".d = {
              user = host.primaryUser;
              group = config.users.users.${host.primaryUser}.group;
              mode = "0700";
            };
          };

          networking.firewall = {
            allowedTCPPorts = [ 21 ];
            allowedTCPPortRanges = [
              {
                from = 51000;
                to = 51999;
              }
            ];
          };
        };
    };
  };
}
