{
  den.aspects = {
    programs.desktop.media.mpv = {

      darwinApplications = {
        homebrew.casks = [
          "iina"
          "iina+"
        ];
      };

      hmDarwin = { lib, ... }: {
        programs.mpv.enable = lib.mkForce false;
      };
    };

  };
}
