{ den, ... }: {
  # Hosts explicitly assign this role; identity and credentials are separate choices.
  den.aspects.profiles.personal.includes = [
    den.aspects.shell.zsh
    den.aspects.home.git
    den.aspects.home.ssh-github
  ];
}
