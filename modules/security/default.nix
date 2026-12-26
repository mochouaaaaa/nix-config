{ den, ... }: {
  den.aspects.security.all.includes = [
    den.aspects.security.sudo
    den.aspects.security.local-auth
  ];
  den.aspects.security.selected = den.lib.mkSelector {
    path = "security";
  };
}
