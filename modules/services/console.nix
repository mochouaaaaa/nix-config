{
  den.aspects = {
    core.console.nixos = { config, pkgs, ... }: {

      services.bootvine.enable = true;

      fonts.packages = with pkgs; [
        hack-font
        dejavu_fonts
        noto-fonts-cjk-sans
      ];

      services.kmscon = {
        enable = !(config.wsl.enable or false);
        extraOptions = "--term xterm-256color";
        config = {
          font-name = "Hack";
          font-size = 22;
          hwaccel = config.hardware.graphics.enable;
        };
      };
    };
  };

}
