{
  den,
  ...
}:
{
  den.aspects.profiles.cli.base = {
    includes = [
      den.aspects.programs.cli.core
      den.aspects.programs.cli.fd
      den.aspects.programs.cli.jq
      den.aspects.programs.cli.ripgrep
    ];
  };

  den.aspects.profiles.cli.interactive = {
    includes = [
      den.aspects.profiles.cli.base
      den.aspects.programs.terminals.tmux
      den.aspects.programs.cli.bat
      den.aspects.programs.cli.btop
      den.aspects.programs.cli.eza
      den.aspects.programs.cli.fastfetch
      den.aspects.programs.cli.television
      den.aspects.programs.cli.fzf
      den.aspects.programs.cli.lazydocker
      den.aspects.programs.cli.lazygit
      den.aspects.programs.cli.yazi
      den.aspects.programs.cli.zoxide
    ];
  };

  den.aspects.profiles.cli.development = {
    includes = [
      den.aspects.profiles.cli.interactive
      den.aspects.programs.cli.direnv
      den.aspects.development.editors.neovim
    ];
  };

  den.aspects.profiles.cli.system = {
    includes = [
      den.aspects.profiles.cli.base
      den.aspects.programs.cli.iets
    ];
  };
}
