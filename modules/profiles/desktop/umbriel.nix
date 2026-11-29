{ den, ... }: {
  den.aspects = {

    desktop-umbriel = {
      includes = with den.aspects; [
        desktop-common
      ];

      nixos = { };
    };

  };
}
