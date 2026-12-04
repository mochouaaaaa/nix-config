{
  den.aspects = {
    programs.cli.provides.zoxide.homeManager = { config, ... }: {
      home.shellAliases.j = "z";

      programs.zoxide = {
        enable = true;
        enableBashIntegration = config.programs.bash.enable;
        enableFishIntegration = config.programs.fish.enable;
        enableZshIntegration = config.programs.zsh.enable;
      };
    };
  };
}
