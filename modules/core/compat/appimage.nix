{
  den.aspects.core.compat.provides.appimage.nixos =
    { pkgs, ... }:
    {
      programs.appimage = {
        enable = true;
        package = pkgs.appimage-run.override {
          extraPkgs = pkgs: [
            pkgs.ffmpeg.lib
            pkgs.imagemagick
          ];
        };
        binfmt = true;
      };
    };
}
