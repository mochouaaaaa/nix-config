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
          gnome = {
            gnome-keyring.enable = true;
            gcr-ssh-agent.enable = false;
          };
        };
      };
    };

    desktop.sessions.hyprland.includes = [ den.aspects.desktop.keyring ];
    desktop.sessions.niri.includes = [ den.aspects.desktop.keyring ];
  };
}
