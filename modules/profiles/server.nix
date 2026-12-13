{ den, lib, ... }:
{
  den.aspects.profiles.server = {
    base.includes = [
      den.aspects.profiles.base
      den.aspects.profiles.cli.system
    ];
    base.nixos = { pkgs, ... }: {
      boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_6_18;
    };

    development =
      {
        languages ? [
          "nix"
          "go"
          "python"
          "rust"
          "node"
        ],
        ...
      }:
      {
        includes = [
          den.aspects.profiles.server.base
          (den.aspects.profiles.development { inherit languages; })
        ];
      };

    monitoring.includes = [ den.aspects.services.prometheus.node-exporter ];

    workloads =
      {
        services ? [ ],
        databases ? [ ],
        virtualisation ? [ ],
        ...
      }:
      {
        includes = [
          (den.aspects.services.selected { enabled = services; })
          (den.aspects.services.databases.selected { enabled = databases; })
          (den.aspects.services.virtualisation.selected { enabled = virtualisation; })
        ];
      };
  };
}
