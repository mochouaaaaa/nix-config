{ den, ... }: {
  den.aspects = {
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
              lib.optionals config.services.gnome.gnome-keyring.enable
                [
                  {
                    directory = ".local/share/keyrings";
                    mode = "0700";
                  }
                ];
          };
      })
    ];

    desktop.provides.keyring = _: {
      services = {
        gnome = {
          gnome-keyring.enable = true;
          gcr-ssh-agent.enable = false;
        };
      };
    };

    desktop.sessions.hyprland.includes = [ den.aspects.desktop._.keyring ];
    desktop.sessions.niri.includes = [ den.aspects.desktop._.keyring ];
  };
}
