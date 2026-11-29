{ den, ... }: {
  den.aspects = {
    preservation.nixos =
      {
        lib,
        config,
        username,
        ...
      }:
      {
        profiles.preservation.users.${username}.directories =
          lib.optionals config.services.gnome.gnome-keyring.enable
            [
              {
                directory = ".local/share/keyrings";
                mode = "0700";
              }
            ];
      };

    desktop.provides.keyring = _: {
      services = {
        gnome = {
          gnome-keyring.enable = true;
          gcr-ssh-agent.enable = false;
        };
      };
    };

    desktop-hyprland.includes = [ den.aspects.desktop._.keyring ];
    desktop-niri.includes = [ den.aspects.desktop._.keyring ];
  };
}
