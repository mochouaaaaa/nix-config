{ den, ... }:
{
  excludes = [ den.aspects.hardware._.kvm ];

  includes = with den.aspects; [
    profiles.server.deployment
    preservation

    ({ user }: {
      nixos.users.users.${user.userName}.openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIECNEOhSUgaHrFy8WYaHcFTTyeBDaS2bNXj/mE7RCkGo nn.mochou+github@gmail.com"
      ];
    })
  ];

  os = { host, ... }: {
    networking.hostName = host.hostName;
  };

  nixos = { host, ... }: {
    networking.networkmanager.enable = true;
    nixpkgs.hostPlatform = host.system;

    # Generic QEMU/UTM guest hardware.
    boot.initrd.availableKernelModules = [
      "ahci"
      "virtio_pci"
      "virtio_blk"
      "virtio_scsi"
      "xhci_pci"
      "usbhid"
      "sd_mod"
    ];

    boot.loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    services.qemuGuest.enable = true;
  };
}
