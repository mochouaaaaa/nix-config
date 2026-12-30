{
  nixos = {
    networking.networkmanager.enable = true;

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

    boot.loader.efi.canTouchEfiVariables = true;

    services.qemuGuest.enable = true;
  };
}
