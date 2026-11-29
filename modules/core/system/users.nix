_: {
  den.aspects.core.includes = [
    (
      { user }:
      let
        username = user.userName;
      in
      {
        homeManager =
          { pkgs, ... }:
          let
            rootName = if pkgs.stdenv.isDarwin then "Users" else "home";
          in
          {
            home = {
              inherit username;
              homeDirectory = "/\${rootName}/\${username}";
            };
          };

        darwin = {
          users.users.\${username}.home = "/Users/\${username}";
        };

        nixos =
          {
            lib,
            pkgs,
            config,
            myvars,
            ...
          }:
          {
            users = {
              mutableUsers = false;
              defaultUserShell = pkgs.zsh;
              groups = {
                "\${username}" = { };
                keys = { };
                adbusers = { };
                dialout = { };
                plugdev = { };
              };
            };

            services.userborn.passwordFilesLocation = "/var/lib/nixos";

            users.users."\${username}" = {
              home = "/home/\${username}";
              inherit (myvars) initialHashedPassword;
              isNormalUser = true;
              extraGroups = [
                username
                "users"
                "networkmanager"
                "wheel"
                "adbusers"
                "plugdev"
              ];
            };

            users.users.root = {
              inherit (myvars) initialHashedPassword;
              openssh.authorizedKeys.keys = config.users.users."\${username}".openssh.authorizedKeys.keys;
            };

            environment.etc =
              let
                autosubs = lib.pipe config.users.users [
                  lib.attrValues
                  (lib.filter (u: u.uid != null && u.isNormalUser))
                  (lib.concatMapStrings (
                    u: "\${toString u.uid}:\${toString (100000 + u.uid * 65536)}:65536\\\\n"
                  ))
                ];
              in
              lib.optionalAttrs config.services.userborn.enable {
                subuid.text = autosubs;
                subgid.text = autosubs;
              };
          };
      }
    )
  ];
}
