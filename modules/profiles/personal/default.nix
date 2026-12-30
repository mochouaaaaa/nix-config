{ den, ... }: {
  # The user schema attaches this common profile to every user.
  den.aspects.profiles.personal.includes = [
    den.aspects.shell.zsh
    den.aspects.home.git
    den.aspects.home.ssh-github
  ];
}
