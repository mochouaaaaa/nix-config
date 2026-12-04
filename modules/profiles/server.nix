{ den, ... }:
{
  den.aspects.profiles.server = {
    base.includes = [
      den.aspects.profiles.cli.system
    ];

    deployment.includes = [
      den.aspects.profiles.server.base
    ];

    monitoring.includes = [ den.aspects.services.provides.prometheus.node-exporter ];

    database.postgresql.includes = [ den.aspects.services.databases.provides.postgresql ];

    workloads =
      {
        services ? [ ],
        databases ? [ ],
        containers ? [ ],
        ...
      }:
      {
        includes =
          map (name: den.aspects.services.provides.${name}) services
          ++ map (name: den.aspects.services.databases.provides.${name}) databases
          ++ map (name: den.aspects.services.virtualisation.provides.${name}) containers;
      };
  };
}
