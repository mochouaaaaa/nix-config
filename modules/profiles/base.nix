{ den, ... }:
{
  den.aspects.profiles.base.includes = with den.aspects; [
    core
    openssh
    security.sudo
    profiles.cli.base
  ];
}
