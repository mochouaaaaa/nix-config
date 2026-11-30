{ den, ... }:
{
  includes = with den.aspects; [
    darwin
    core
    env
    system
    security
    homebrew
    services
    agenix
    (agents { disabled = [ ]; })
    profiles.cli.full
    profiles.workstation.development
  ];

  darwin = { host, ... }: {
    networking.hostName = host.hostName;
  };
}
