{
  den.aspects.programs.desktop.notes.obsidian = {
    noctalia-templates = {
      community_ids = [ "obsidian" ];
    };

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
