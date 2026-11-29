{
  den.aspects = {
    darwin = {

      darwin = {
        homebrew.casks = [
          "iina"
          "iina+"
        ];
      };

      homeManager = { lib, ... }: {
        programs.mpv.enable = lib.mkForce false;
      };
    };

  };
}
