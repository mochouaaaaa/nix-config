{
  # Optional compatibility environment for software that expects a conventional
  # FHS runtime. Hosts opt in explicitly instead of inheriting it from nixos.core.
  den.aspects.core.compat.fhs.nixos =
    { pkgs, ... }:
    let
      fhsArgs = pkgs.appimageTools.defaultFhsEnvArgs;
    in
    {
      environment.systemPackages = [
        (pkgs.buildFHSEnv (
          fhsArgs
          // {
            name = "fhs";
            targetPkgs =
              pkgs:
              (fhsArgs.targetPkgs pkgs)
              ++ [
                pkgs.pkg-config
                pkgs.zsh
              ];
            profile = "export FHS=1";
            runScript = "zsh";
            # extraOutputsToInstall = [ "dev" ];
          }
        ))
        pkgs.pkg-config
      ];

      programs.appimage = {
        enable = true;
        binfmt = true;
        package = pkgs.appimage-run.override {
          extraPkgs = pkgs: [
            pkgs.ffmpeg.lib
            pkgs.libepoxy
            pkgs.imagemagick
          ];
        };
      };

      programs.nix-ld = {
        enable = true;
        libraries =
          (fhsArgs.targetPkgs pkgs)
          ++ (fhsArgs.multiPkgs pkgs)
          ++ (with pkgs; [
            readline
            ncurses
            libffi
            sqlite
            tcl
            tk
            dbus
            dbus-glib
            glib
            libgpg-error
          ]);
      };
    };
}
