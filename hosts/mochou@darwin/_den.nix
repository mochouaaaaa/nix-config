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

  os = { host, ... }: {
    networking.hostName = host.hostName;
  };
}
