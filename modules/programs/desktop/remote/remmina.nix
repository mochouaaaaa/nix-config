{

  den.aspects.programs.desktop.remote.remmina = {
    desktop-window-settings = [
      {
        id = "org.remmina.Remmina";
        floating = true;
      }
    ];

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
