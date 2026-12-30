{
  nixos =
    {
      pkgs,
      ...
    }:
    {
      boot = {

        initrd = {
          systemd.emergencyAccess = true;
        };

        kernelModules = [
          "vfio-pci"
          "ext4"
        ];
        extraModulePackages = [ ];
        supportedFilesystems = [
          "ext4"
          "btrfs"
          "xfs"
          "ntfs"
          "fat"
          "vfat"
          "exfat"
        ];

        loader = {
          limine = {
            extraEntries = ''
              /Windows
                protocol: efi
                path: uuid(d3e7ba79-ce08-4f78-bf4f-8c28d41ee039):/EFI/Microsoft/Boot/bootmgfw.efi
            '';
          };
          efi = {
            canTouchEfiVariables = true;
            efiSysMountPoint = "/boot";
          };
        };
      };

      environment.systemPackages = with pkgs; [
        clinfo
        pkgsRocm.blender
      ];

      systemd.tmpfiles.rules = [
        "L+ /opt/rocm/hip   -    -    -     -    ${pkgs.rocmPackages.clr}"
      ];

    };
}
