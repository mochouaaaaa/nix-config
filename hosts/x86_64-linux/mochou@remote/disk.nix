{
  host.settings.remote-install.enable = true;

  nixos =
    {
      config,
      inputs,
      lib,
      host,
      ...
    }:
    let
      preservationPath = host.settings.preservation.persistencePath;
      installDiskDevice = builtins.getEnv "INSTALL_DISK_DEVICE";
      preserved = config.preservation.enable or false;
      # With preservation the subvolumes live under the persistence root; otherwise they are the real root.
      rootMount = if preserved then preservationPath else "/";
      subMount = dir: if preserved then "${preservationPath}/${dir}" else "/${dir}";
      btrfsOpts = [
        "noatime"
        "compress-force=zstd"
      ];
    in
    {
      imports = [ inputs.disko.nixosModules.disko ];

      disko.devices = {
        nodev = lib.mkIf preserved {
          "/" = {
            fsType = "tmpfs";
            mountOptions = [
              "nosuid"
              "nodev"
              "relatime"
              "mode=755"
            ];
          };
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
                      mountOptions = btrfsOpts;
                    };
                    "/@rootfs" = {
                      mountpoint = rootMount;
                      mountOptions = btrfsOpts;
                    };
                    "/@home" = {
                      mountpoint = subMount "home";
                      mountOptions = btrfsOpts;
                    };
                    "/@var" = {
                      mountpoint = subMount "var";
                      mountOptions = btrfsOpts;
                    };
                  };
                };
              };
            };
          };
        };
      };

      fileSystems = lib.mkMerge [
        # Disko defines the mounts; keep boot ordering metadata alongside the layout.
        { "/nix".neededForBoot = true; }
        (lib.mkIf preserved {
          ${preservationPath} = {
            depends = [ "/nix" ];
            neededForBoot = true;
          };
          "${preservationPath}/home" = {
            depends = [ preservationPath ];
            neededForBoot = true;
          };
          "${preservationPath}/var".depends = [ preservationPath ];
        })
      ];
    };
}
