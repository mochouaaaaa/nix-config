{ den, ... }: {
  den.aspects = {

    desktop-kde = {
      includes = with den.aspects; [
        desktop-common
      ];

      nixos = { };
    };

  };
}
