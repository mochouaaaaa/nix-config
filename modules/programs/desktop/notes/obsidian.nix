{
  den.aspects.programs.desktop.notes.obsidian = {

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

    darwinApplications = {
      homebrew.casks = [ "obsidian" ];
    };
  };

}
