{
  den.aspects.services.databases.mysql = {
    persist.directories = [
      {
        directory = "/var/lib/mysql";
        user = "mysql";
        group = "mysql";
        mode = "0700";
      }
    ];
    darwin = {
      homebrew.brews = [
        {
          name = "mariadb";
          link = true;
          start_service = true;
          restart_service = true;
          conflicts_with = [ "mariadb" ];
        }
      ];
    };

    nixos =
      {
        pkgs,
        host,
        ...
      }:
      {
        # networking.firewall.allowedTCPPorts = [ 3306 ];
        # networking.firewall.interfaces."enp3s0".allowedTCPPorts = [ 3306 ];

        services.mysql = {
          enable = true;
          package = pkgs.mariadb;
          ensureUsers = [
            {
              name = host.primaryUser;
              ensurePermissions = {
                "`${host.primaryUser}`.*" = "ALL PRIVILEGES";
              };
            }
          ];
          ensureDatabases = [ host.primaryUser ];
          settings = {
            mysqld = {
              bind-address = "127.0.0.1";
              port = 3306;
              key_buffer_size = "64M";
              table_cache = 1600;
              log-error = "/var/log/mysql_err.log";
              plugin-load-add = [
                "server_audit"
                "ed25519=auth_ed25519"
              ];
            };
            mysqldump = {
              quick = true;
              max_allowed_packet = "16M";
            };
          };
        };
      };
  };
}
