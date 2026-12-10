{ den, ... }: {
  den.aspects.services.all.includes = [
    den.aspects.services.avahi
    den.aspects.services.ftp
    den.aspects.services.nginx
    den.aspects.services.ollama
    den.aspects.services.prometheus.node-exporter
    den.aspects.services.samba
    den.aspects.services.uptermd
  ];
  den.aspects.services.selected = { enabled, ... }: {
    includes = map (name: den.aspects.services.${name}) enabled;
  };
}
