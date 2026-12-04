{ den, inputs, ... }:
{
  includes = [
    den.aspects.linux
    (den.aspects.services.dns.configured { enabled = [ "mosdns" ]; })

    (den.aspects.profiles.server.workloads {
      services = [
        "nginx"
      ];
    })
  ];

  nixos =
    {
      host,
      lib,
      ...
    }:
    {
      imports = [ inputs.microvm.nixosModules.microvm ];
      nixpkgs.hostPlatform = host.system;

      networking = {
        useDHCP = true;
        firewall.allowedTCPPorts = [ 80 ];
      };

      fileSystems."/" = {
        device = "rootfs";
        fsType = "tmpfs";
        options = [
          "size=50%"
          "mode=0755"
        ];
        neededForBoot = true;
      };

      microvm = {
        hypervisor = "qemu";
        vcpu = 2;
        mem = 4048;
        storeOnDisk = false;
        writableStoreOverlay = "/nix/.rw-store";
        interfaces = [
          {
            type = "user";
            id = "usernet";
            mac = "02:00:00:00:00:01";
          }
        ];
        shares = [
          {
            source = "/nix/store";
            mountPoint = "/nix/.ro-store";
            tag = "ro-store";
            proto = "9p";
            readOnly = true;
          }
        ];
      };

      nix = {
        gc.automatic = lib.mkForce false;
        optimise.automatic = lib.mkForce false;
        settings.auto-optimise-store = lib.mkForce false;
      };
    };
}
