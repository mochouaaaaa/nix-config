{ den, ... }:
{
  den.aspects.programs.desktop.communication.configured = { communication }: {
    includes = map (
      program: den.aspects.programs.desktop.communication.provides.${program}
    ) communication;
    homeManager = _: { };
  };
}
