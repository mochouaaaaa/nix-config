{
  nixos =
    {
      host,
      inputs,
      ...
    }:
    let
      installDiskDevice = builtins.getEnv "INSTALL_DISK_DEVICE";
      persistencePath = host.settings.preservation.persistencePath;
    in
    {
      imports = [ inputs.disko.nixosModules.disko ];

      disko.devices = {
        nodev."/" = {
          fsType = "tmpfs";
          mountOptions = [
            "nosuid"
            "nodev"
            "relatime"
            "mode=755"
          ];
        };

        disk.remote = {
          type = "disk";
          device = if installDiskDevice != "" then installDiskDevice else "/dev/vda";
          content = {
            type = "gpt";
            partitions = {
              ESP = {
                priority = 1;
                name = "ESP";
                start = "1M";
                end = "1025M";
                type = "EF00";
                content = {
                  type = "filesystem";
                  format = "vfat";
                  mountpoint = "/boot";
                  mountOptions = [
                    "umask=0077"
                    "fmask=0022"
                    "dmask=0022"
                  ];
                };
              };

              swap = {
                size = "10G";
                content.type = "swap";
              };

              root = {
                size = "100%";
                content = {
                  type = "btrfs";
                  extraArgs = [ "-f" ];
                  subvolumes = {
                    "/" = {
                      mountpoint = "/btr_pool";
                      mountOptions = [ "subvolid=5" ];
                    };

                    "/nix" = {
                      mountpoint = "/nix";
                      mountOptions = [
                        "noatime"
                        "compress-force=zstd"
                      ];
                    };

                    "/@rootfs" = {
                      mountpoint = persistencePath;
                      mountOptions = [
                        "noatime"
                        "compress-force=zstd"
                      ];
                    };

                    "/@home" = {
                      mountpoint = "${persistencePath}/home";
                      mountOptions = [
                        "noatime"
                        "compress-force=zstd"
                      ];
                    };

                    "/@var" = {
                      mountpoint = "${persistencePath}/var";
                      mountOptions = [
                        "noatime"
                        "compress-force=zstd"
                      ];
                    };
                  };
                };
              };
            };
          };
        };
      };

      fileSystems = {
        # Disko defines the mounts; keep boot ordering metadata alongside the layout.
        "/nix".neededForBoot = true;
        ${persistencePath} = {
          depends = [ "/nix" ];
          neededForBoot = true;
        };
        "${persistencePath}/home" = {
          depends = [ persistencePath ];
          neededForBoot = true;
        };
        "${persistencePath}/var".depends = [ persistencePath ];
      };
    };
}
