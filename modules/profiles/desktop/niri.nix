{ den, ... }: {
  den.aspects = {

    desktop-niri = {
      includes = with den.aspects; [
        desktop-common
        workstation

        desktop-shell._.noctalia
        (display-managers { dm = "noctalia"; })
        launcher._.vicinae
      ];
      nixos = { };
    };

  };
}
