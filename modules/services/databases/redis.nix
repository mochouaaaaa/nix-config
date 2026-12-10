{
  den.aspects = {
    services.databases.redis = {
      persist.directories = [
        {
          directory = "/var/lib/redis-main";
          user = "redis-main";
          group = "redis-main";
          mode = "0700";
        }
      ];
      includes = [
        ({ user, ... }: {
          nixos.users.users.${user.userName} = {
            extraGroups = [ "redis-main" ];
          };
        })
      ];

      hmDarwin =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          stateDirectory = "${config.xdg.stateHome}/redis";
        in
        {
          home.packages = [ pkgs.redis ];
          home.activation.redisStateDirectory = config.lib.dag.entryAfter [ "writeBoundary" ] ''
            run ${pkgs.coreutils}/bin/install -d -m 0700 ${lib.escapeShellArg stateDirectory}
          '';
          launchd.agents.redis = {
            enable = true;
            config = {
              ProgramArguments = [
                "${pkgs.redis}/bin/redis-server"
                "--port"
                "0"
                "--unixsocket"
                "${stateDirectory}/redis.sock"
                "--unixsocketperm"
                "600"
                "--dir"
                stateDirectory
                "--appendonly"
                "yes"
              ];
              KeepAlive = true;
              RunAtLoad = true;
            };
          };
        };

      nixos = { lib, config, ... }: {
        assertions = [
          {
            assertion =
              config.services.redis.servers.main.port == 0
              || config.services.redis.servers.main.requirePassFile != null
              || (config.services.redis.servers.main.settings.aclfile or null) != null;
            message = "Redis TCP access requires requirePassFile or an ACL file; port = 0 uses the authorised Unix socket.";
          }
        ];
        services.redis.servers."main" = {
          enable = true;
          # Socket permissions restrict local access; TCP needs explicit authentication.
          port = lib.mkDefault 0;

          bind = "127.0.0.1";
          openFirewall = false;

          save = [
            [
              900
              1
            ]
            [
              300
              10
            ]
            [
              60
              10000
            ]
          ];
          appendOnly = true;

          settings = {
            maxmemory = "512mb";
            maxmemory-policy = "allkeys-lru";
          };

          unixSocket = "/run/redis-main/redis.sock";
          unixSocketPerm = 660;
        };

      };
    };
  };
}
