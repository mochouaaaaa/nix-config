{ den, ... }:
{
  den.aspects.profiles.server = {
    base.includes = [
      den.aspects.core
      den.aspects.profiles.cli.system
    ];

    deployment.includes = [
      den.aspects.profiles.server.base
      den.aspects.services._.openssh
    ];

    monitoring.includes = [ den.aspects.services._.prometheus.node-exporter ];

    database.postgresql.includes = [ den.aspects.databases._.postgresql ];

    workloads =
      {
        services ? [ ],
        databases ? [ ],
        containers ? [ ],
        ...
      }:
      {
        includes =
          map (name: den.aspects.services._.${name}) services
          ++ map (name: den.aspects.databases._.${name}) databases
          ++ map (name: den.aspects.virtualisation._.${name}) containers;
      };
  };
}
