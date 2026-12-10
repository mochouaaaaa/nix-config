{ den, ... }: {
  den.aspects.agents.all.includes = [
    den.aspects.agents.codex
    den.aspects.agents.antigravity
    den.aspects.agents.mcp
  ];
  den.aspects.agents.selected = { enabled, ... }: {
    includes = map (name: den.aspects.agents.${name}) enabled;
  };
}
