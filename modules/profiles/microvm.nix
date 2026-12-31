{
  den,
  inputs,
  ...
}:
{
  flake-file.inputs.microvm = {
    url = "github:microvm-nix/microvm.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # Guest defaults are shared by independent hosts; host stateVersion stays explicit.
  den.aspects.profiles.microvm.base = {
    includes = [
      den.aspects.profiles.server.base
    ];
    microvm =
      { lib, ... }:
      {
        microvm = {
          hypervisor = lib.mkDefault "qemu";
          vcpu = lib.mkDefault 2;
          mem = lib.mkDefault 4048;
          storeOnDisk = lib.mkDefault false;
          writableStoreOverlay = lib.mkDefault "/nix/.rw-store";
          interfaces = lib.mkDefault [
            {
              type = "user";
              id = "usernet";
              mac = "02:00:00:00:00:01";
            }
          ];
          shares = lib.mkDefault [
            {
              source = "/nix/store";
              mountPoint = "/nix/.ro-store";
              tag = "ro-store";
              proto = "9p";
              readOnly = true;
            }
          ];
        };
      };

    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        registerViaSystemd =
          config.system.nixos-init.enable && config.nix.enable && !config.microvm.registerClosure;
        registration = pkgs.closureInfo { rootPaths = [ config.system.build.toplevel ]; };
      in
      {
        imports = [ inputs.microvm.nixosModules.microvm ];
        system.build.microvmRunner = config.microvm.declaredRunner;
        networking.useDHCP = lib.mkDefault true;
        fileSystems."/" = lib.mkDefault {
          device = "rootfs";
          fsType = "tmpfs";
          options = [
            "size=50%"
            "mode=0755"
          ];
          neededForBoot = true;
        };
        # Upstream registration uses postBootCommands, which nixos-init cannot run.
        microvm.registerClosure = lib.mkDefault (!config.system.nixos-init.enable);
        microvm.kernelParams = lib.mkIf registerViaSystemd [ "regInfo=${registration}/registration" ];
        systemd.services.microvm-register-closure = lib.mkIf registerViaSystemd {
          description = "Register the MicroVM system closure in the guest Nix database";
          wantedBy = [ "multi-user.target" ];
          before = [ "nix-daemon.service" ];
          unitConfig.RequiresMountsFor = [
            "/nix/store"
            "/nix/var/nix"
          ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
          };
          # Keep the closure reference in kernelParams, outside the system closure itself.
          script = ''
            read -r -a parameters < /proc/cmdline
            for parameter in "''${parameters[@]}"; do
              case "$parameter" in
                regInfo=*)
                  exec ${config.nix.package}/bin/nix-store --load-db < "''${parameter#regInfo=}"
                  ;;
              esac
            done
            echo "Missing MicroVM closure registration parameter" >&2
            exit 1
          '';
        };
        systemd.services.nix-daemon = lib.mkIf registerViaSystemd {
          requires = [ "microvm-register-closure.service" ];
          after = [ "microvm-register-closure.service" ];
        };
        nix = {
          gc.automatic = lib.mkForce false;
          optimise.automatic = lib.mkForce false;
          settings.auto-optimise-store = lib.mkForce false;
        };
      };
  };

  den.aspects.profiles.microvm.persistent = {
    includes = [
      den.aspects.profiles.microvm.base
      # den.aspects.preservation
    ];
    microvm =
      {
        host,
        lib,
        ...
      }:
      {
        microvm.volumes = lib.mkDefault [
          {
            image = "${host.hostName}-nix.img";
            mountPoint = "/nix";
            label = "microvm-nix";
            size = 4096;
          }
        ];
      };
    nixos.fileSystems."/nix".neededForBoot = true;
  };
}
