{

  den.aspects.programs.terminals.kitty = {
    darwinApplications = {
      homebrew.casks = [
        "kitty"
      ];
    };

    hmDarwin =
      { lib, ... }:
      {
        programs.kitty = {
          package = lib.mkForce null;
          autoThemeFiles = {
            light = "Catppuccin-Latte";
            dark = "Catppuccin-Mocha";
            noPreference = "Catppuccin-Mocha";
          };
          darwinLaunchOptions = [
            "--single-instance"
            "--listen-on=unix:/tmp/mykitty.sock"
          ];
        };
        # xdg.configFile = {
        #   "kitty/kitty.app.icns".source = "${cfg.icon}/kitty-dark.icns";
        # };

      };
  };
}
