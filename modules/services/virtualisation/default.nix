{ den, ... }:
{
  den.aspects.services.virtualisation.selected = den.lib.mkSelector {
    path = "services.virtualisation";
    choices = [
      "orbstack"
      "podman"
      "qemu"
      "virtualbox"
      "vmware"
    ];
  };
}
