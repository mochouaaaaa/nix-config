{
  den.aspects.programs.desktop.media.provides.splayer = {

    persistHome.directories = [ ".config/SPlayer" ];

    homeManager = { pkgs, ... }: {

      home.packages = with pkgs; [
        splayer-next
      ];

    };
  };

}
