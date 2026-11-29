{ den, ... }: {
  den.aspects = {

    desktop-hyprland = {
      includes = with den.aspects; [
        desktop-common
        workstation
      ];

      nixos = { };
    };

  };
}
