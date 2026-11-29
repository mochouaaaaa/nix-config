{ den, ... }:
{
  den.aspects = {
    desktop-communication = { communication }: {
      includes = map (program: den.aspects.communication._.${program}) communication;
      homeManager = _: { };
    };
  };
}
