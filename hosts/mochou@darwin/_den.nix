{ den, ... }:
{
  includes = with den.aspects; [
    darwin
    core
    env
    system.defaults
    security
    homebrew
    services
    agenix
    programs.editors.vscode
  ];

  darwin = { hostName, ... }: {
    networking.hostName = hostName;
  };
}
