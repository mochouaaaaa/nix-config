{ den, ... }: {
  den.aspects.hardware.selected = den.lib.mkSelector {
    path = "hardware";
  };
}
