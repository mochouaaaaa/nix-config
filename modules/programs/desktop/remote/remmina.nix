{

  den.aspects.programs.desktop.remote.remmina = {

    persistHome.directories = [
      ".config/remmina"
      ".local/share/remmina"
    ];

    hmLinux = {
      services.remmina = {
        enable = true;
        systemdService = {
          enable = false;
        };
      };
    };
  };

}
