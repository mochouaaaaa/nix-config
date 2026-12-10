{
  den.aspects.programs.desktop.media.splayer = {

    persistHome.directories = [ ".config/SPlayer" ];

    homeManager = { pkgs, ... }: {

      home.packages = with pkgs; [
        splayer-next
      ];

    };
  };

}
