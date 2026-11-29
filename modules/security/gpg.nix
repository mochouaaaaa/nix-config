{ den, ... }:
{
  den.aspects = {
    security.provides.gpg = {
      homeManager = { pkgs, config, ... }: {
        programs.gpg.enable = true;

        services = {
          ssh-agent.enable = false;

          gpg-agent = {
            enable = true;
            enableSshSupport = true;
            enableExtraSocket = true;
            enableZshIntegration = config.programs.zsh.enable;
            pinentry.package = pkgs.pinentry-gnome3;
            defaultCacheTtlSsh = 3600;
            defaultCacheTtl = 3600;
            maxCacheTtl = 7200;
            maxCacheTtlSsh = 7200;
            extraConfig = ''
              allow-loopback-pinentry
              allow-preset-passphrase
            '';
          };
        };
      };
    };

    # GCR's D-Bus services are only needed on NixOS hosts that enable GPG.
    "services.base" = {
      includes = [
        ({ user }: {
          nixos =
            {
              lib,
              pkgs,
              config,
              ...
            }:
            {
              services.dbus.packages =
                lib.optionals config.home-manager.users.${user.userName}.programs.gpg.enable
                  [ pkgs.gcr_3 ];
            };
        })
      ];
    };

    # Linux hosts compose the reusable GPG Home Manager provider.
    linux.includes = [ den.aspects.security._.gpg ];
  };
}
