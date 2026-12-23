{ den, ... }: {
  den.aspects = {
    desktop.keyring = {

      persistHome.directories = [
        {
          directory = ".local/share/keyrings";
          mode = "0700";
        }
      ];

      nixos = _: {
        services = {
          oo7.enable = true;
          gnome = {
            gnome-keyring.enable = false;
            gcr-ssh-agent.enable = false;
          };
        };
      };
    };

    desktop.sessions.hyprland.includes = [ den.aspects.desktop.keyring ];
    desktop.sessions.niri.includes = [ den.aspects.desktop.keyring ];
    desktop.sessions.umbriel.includes = [ den.aspects.desktop.keyring ];
    desktop.sessions.kde.includes = [ den.aspects.desktop.keyring ];
  };
}
