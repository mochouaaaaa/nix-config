{ den, ... }: {
  den.aspects.profiles.workstation.base = {
    includes = [
      den.aspects.profiles.cli.base
      den.aspects.programs.editors.vscode
      den.aspects.programs.terminals.kitty
    ];
    homeManager = _: { };
  };

  den.aspects.profiles.workstation.development =
    {
      languages ? [
        "python"
        "go"
        "rust"
        "node"
      ],
      ...
    }:
    {
      includes = [
        den.aspects.profiles.workstation.base
        den.aspects.profiles.cli.development
        (den.aspects.development.languages { inherit languages; })
      ];
      homeManager = _: { };
    };

  den.aspects.profiles.workstation.system = {
    includes = [
      den.aspects.profiles.workstation.base
      den.aspects.profiles.cli.system
    ];
    homeManager = _: { };
  };

  den.aspects.profiles.workstation.remote = {
    includes = [
      den.aspects.profiles.workstation.base
      den.aspects.programs.desktop.remote
    ];
    homeManager = _: { };
  };

  den.aspects.profiles.workstation.full = {
    includes = [
      den.aspects.profiles.workstation.development
      den.aspects.profiles.workstation.system
      den.aspects.profiles.workstation.remote
    ];
    homeManager = _: { };
  };
}
