{

  den.aspects.programs.desktop.remote.provides.remmina = {

    persistHome.directories = [
      ".config/remmina"
      ".local/share/remmina"
    ];

    homeManager = {
      services.remmina = {
        enable = true;
        systemdService = {
          enable = false;
        };
      };
    };
  };

}
