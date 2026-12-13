{ den, ... }: {
  den.aspects.development.codeing.all.includes = [
    den.aspects.development.codeing.codex
    den.aspects.development.codeing.antigravity
    den.aspects.development.codeing.mcp
  ];
  den.aspects.development.codeing.selected = { enabled, ... }: {
    includes = map (name: den.aspects.development.codeing.${name}) enabled;
  };
}
