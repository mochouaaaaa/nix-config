{ den, ... }: {
  den.aspects = {
    cli = {
      includes = [
        den.aspects.cli._.git
        den.aspects.cli._.terminals-tmux
        den.aspects.cli._.system-ssh
        den.aspects.cli._.direnv
        den.aspects.cli._.core
        den.aspects.cli._.bat
        den.aspects.cli._.btop
        den.aspects.cli._.eza
        den.aspects.cli._.fastfetch
        den.aspects.cli._.fd
        den.aspects.cli._.jq
        den.aspects.cli._.nh
        den.aspects.cli._.ripgrep
        den.aspects.cli._.television
        den.aspects.cli._.fzf
        den.aspects.cli._.lazydocker
        den.aspects.cli._.lazygit
        den.aspects.cli._.yazi
        den.aspects.cli._.zoxide
        den.aspects.editors._.neovim
      ];

      # Keep the aggregate available as a Home Manager module.
      homeManager = _: { };
    };
  };
}
