{
  nixos =
    {
      config,
      lib,
      host,
      ...
    }:
    let
      preservationPath = host.settings.preservation.persistencePath;
      device = "/dev/disk/by-uuid/5c33a7a0-f3e6-4454-a129-46c5f277b430";
    in
    {
      fileSystems = lib.mkMerge [
        {
          "/nix" = {
            options = [
              "subvol=nix"
              "noatime"
              "compress-force=zstd"
            ];
            neededForBoot = true;
          };

          "/boot".options = [
            "fmask=0022"
            "dmask=0022"
          ];
        }

        # Ephemeral root and persistent subvolumes only apply with the preservation aspect.
        (lib.mkIf (config.preservation.enable or false) {
          "/" = {
            device = lib.mkForce "tmpfs";
            fsType = lib.mkForce "tmpfs";
            options = [
              "relatime"
              "mode=755"
            ];
          };

          ${preservationPath} = {
            inherit device;
            fsType = "btrfs";
            options = [ "subvol=@rootfs,compress-force=zstd,noatime" ];
            depends = [ "/nix" ];
            neededForBoot = true;
          };

          "${preservationPath}/home" = {
            inherit device;
            fsType = "btrfs";
            options = [ "subvol=@home,compress-force=zstd,noatime" ];
            depends = [ preservationPath ];
          };

          "${preservationPath}/var" = {
            inherit device;
            fsType = "btrfs";
            options = [ "subvol=@var,compress-force=zstd,noatime" ];
            depends = [ preservationPath ];
          };
        })
      ];

      powerManagement.cpuFreqGovernor = lib.mkDefault "powersave";
    };
}
