{
  den.aspects.desktop.mission-center = {
    desktop-window-settings = [
      {
        id = "io.missioncenter.MissionCenter";
        floating = true;
        size = {
          width = 0.7;
          height = 0.8;
        };
      }
    ];

    nixos = { pkgs, ... }: {
      services.dbus.packages = [ pkgs.mission-center ];
      environment.systemPackages = [ pkgs.mission-center ];
    };
  };
}
