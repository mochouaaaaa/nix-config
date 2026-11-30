{ den, ... }: {
  den.aspects.profiles.cli.base = {
    includes = [
      den.aspects.cli._.git
      den.aspects.cli._.core
      den.aspects.cli._.fd
      den.aspects.cli._.jq
      den.aspects.cli._.ripgrep
    ];
    homeManager = _: { };
  };

  den.aspects.profiles.cli.interactive = {
    includes = [
      den.aspects.profiles.cli.base
      den.aspects.cli._.terminals-tmux
      den.aspects.cli._.bat
      den.aspects.cli._.btop
      den.aspects.cli._.eza
      den.aspects.cli._.fastfetch
      den.aspects.cli._.television
      den.aspects.cli._.fzf
      den.aspects.cli._.lazydocker
      den.aspects.cli._.lazygit
      den.aspects.cli._.yazi
      den.aspects.cli._.zoxide
    ];
    homeManager = _: { };
  };

  den.aspects.profiles.cli.development = {
    includes = [
      den.aspects.profiles.cli.interactive
      den.aspects.cli._.direnv
      den.aspects.editors._.neovim
    ];
    homeManager = _: { };
  };

  den.aspects.profiles.cli.system = {
    includes = [
      den.aspects.profiles.cli.base
      den.aspects.cli._.system-ssh
      den.aspects.cli._.nh
    ];
    homeManager = _: { };
  };

  den.aspects.profiles.cli.full = {
    includes = [
      den.aspects.profiles.cli.development
      den.aspects.profiles.cli.system
    ];
    homeManager = _: { };
  };
}
