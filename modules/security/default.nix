{ den, ... }: {
  den.aspects.security.all.includes = [
    den.aspects.security.sudo
    den.aspects.security.local-auth
  ];
  den.aspects.security.selected = { enabled, ... }: {
    includes = map (name: den.aspects.security.${name}) enabled;
  };
}
