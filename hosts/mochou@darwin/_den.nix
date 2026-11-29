{ den, ... }:
{
  includes = [
    den.aspects.darwin
    den.aspects.core
    den.aspects.env
    den.aspects."system.defaults"
    den.aspects.security
    den.aspects.homebrew
    den.aspects.services
    den.aspects.agenix
    den.aspects.programs.editors.vscode
  ];

  darwin = { host, ... }: {
    networking.hostName = host.hostName;
  };
}
