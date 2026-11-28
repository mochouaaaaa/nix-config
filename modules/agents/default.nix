{
  flake.aspects = { aspects, ... }: {
    agents.provides.configured = { codes }: {
      includes = map (code: aspects.agents._.${code}) codes;
      homeManager = _: { };
    };
  };
}
