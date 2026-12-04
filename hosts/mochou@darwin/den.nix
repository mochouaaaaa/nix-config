{ den, ... }:
{
  includes = with den.aspects; [
    darwin
    core
    environment
    system
    security
    homebrew
    services
    agenix
    (agents { disabled = [ ]; })
    profiles.cli.full
    profiles.workstation.development
  ];

}
