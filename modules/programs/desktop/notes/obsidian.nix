{
  den.aspects.programs.desktop.notes.provides.obsidian = {

    homeManager = { pkgs, ... }: {
      programs.obsidian = {
        enable = true;
        cli.enable = true;
        package = pkgs.obsidian;
        defaultSettings = {
          themes = [ "Catppuccin" ];
        };
      };
    };

    darwin = {
      homebrew.casks = [ "obsidian" ];
    };
  };

}
