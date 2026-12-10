{ den, lib, ... }:
{
  den.aspects.desktop.display-managers.selected = { enabled, ... }: {
    includes = map (
      name:
      assert lib.assertMsg (
        den.aspects.desktop.display-managers ? ${name}
      ) "Unknown desktop display manager: ${name}";
      den.aspects.desktop.display-managers.${name}
    ) enabled;
  };
}
