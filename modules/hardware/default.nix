{ den, ... }: {
  # Keep the default collection explicit when new hardware aspects are added.
  den.aspects.hardware.all.includes = [
    den.aspects.hardware.desktop
    den.aspects.hardware.cpu-virtualisation
    den.aspects.hardware.audio
    den.aspects.hardware.bluetooth
    den.aspects.hardware.hid-apple
    den.aspects.hardware.udev
    den.aspects.hardware.uinput
    den.aspects.hardware.wifi-tuning
  ];
  den.aspects.hardware.selected = { enabled, ... }: {
    includes = map (name: den.aspects.hardware.${name}) enabled;
  };
}
