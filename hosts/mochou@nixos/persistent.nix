{
  nixos = { lib, host, ... }: {
    fileSystems = {
      "/" = {
        device = lib.mkForce "tmpfs";
        fsType = lib.mkForce "tmpfs";
        options = [
          "relatime"
          "mode=755"
        ];
      };

      "/nix" = {
        options = [
          "subvol=nix"
          "noatime"
          "compress-force=zstd"
        ];
        neededForBoot = true;
      };

      ${host.settings.preservation.persistencePath} = {
        fsType = "btrfs";
        options = [ "subvol=@rootfs,compress-force=zstd,noatime" ];
        depends = [ "/nix" ];
        neededForBoot = true;
      };

      "${host.settings.preservation.persistencePath}/home" = {
        fsType = "btrfs";
        options = [ "subvol=@home,compress-force=zstd,noatime" ];
        depends = [ host.settings.preservation.persistencePath ];
        neededForBoot = true;
      };

      "${host.settings.preservation.persistencePath}/var" = {
        fsType = "btrfs";
        options = [ "subvol=@var,compress-force=zstd,noatime" ];
        depends = [ host.settings.preservation.persistencePath ];
        neededForBoot = true;
      };

      "/boot" = {
        options = [
          "fmask=0022"
          "dmask=0022"
        ];
      };
    };

    powerManagement.cpuFreqGovernor = lib.mkDefault "powersave";

  };
}
