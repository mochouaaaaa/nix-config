{ den, ... }:
{
  den.aspects.programs.desktop.audio.includes = [
    den.aspects.programs.desktop.audio.tools
  ];

  den.aspects.programs.desktop.audio.tools = {
    desktop-window-settings = [
      {
        id = "org.pulseaudio.pavucontrol";
        floating = true;
        size = {
          width = 0.6;
          height = 0.7;
        };
      }
    ];

    noctalia-templates = {
      builtin_ids = [ "cava" ];
    };

    homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        pavucontrol
        playerctl
      ];
      programs.cava = {
        enable = true;
        settings = {
          general.framerate = 60;
          input = {
            method = "pipewire";
            source = "auto";
          };
          smoothing.noise_reduction = 88;
        };
      };
      services.playerctld.enable = true;
    };
  };
}
