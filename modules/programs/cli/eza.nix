{
  den.aspects = {
    programs.cli.eza = {
      "noctalia-templates" = {
        community_ids = [ "eza" ];
      };

      homeManager = { config, ... }: {
        home.shellAliases.tree = "eza --tree";

        programs.eza = {
          enable = true;
          enableBashIntegration = config.programs.bash.enable;
          enableFishIntegration = config.programs.fish.enable;
          enableZshIntegration = config.programs.zsh.enable;
          git = true;
          icons = "auto";
          colors = "auto";
          extraOptions = [ ];
        };
      };
    };
  };
}
