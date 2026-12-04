{
  den,
  ...
}:
{
  den.aspects.profiles.cli.base = {
    includes = [
      den.aspects.programs.cli.provides.core
      den.aspects.programs.cli.provides.fd
      den.aspects.programs.cli.provides.jq
      den.aspects.programs.cli.provides.ripgrep
    ];
  };

  den.aspects.profiles.cli.interactive = {
    includes = [
      den.aspects.profiles.cli.base
      den.aspects.programs.terminals.provides.tmux
      den.aspects.programs.cli.provides.bat
      den.aspects.programs.cli.provides.btop
      den.aspects.programs.cli.provides.eza
      den.aspects.programs.cli.provides.fastfetch
      den.aspects.programs.cli.provides.television
      den.aspects.programs.cli.provides.fzf
      den.aspects.programs.cli.provides.lazydocker
      den.aspects.programs.cli.provides.lazygit
      den.aspects.programs.cli.provides.yazi
      den.aspects.programs.cli.provides.zoxide
    ];
    homeManager = _: { };
  };

  den.aspects.profiles.cli.development = {
    includes = [
      den.aspects.profiles.cli.interactive
      den.aspects.programs.cli.provides.direnv
      den.aspects.development.editors.neovim
    ];
    homeManager = _: { };
  };

  den.aspects.profiles.cli.system = {
    includes = [
      den.aspects.profiles.cli.base
      den.aspects.programs.cli.provides.nh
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
