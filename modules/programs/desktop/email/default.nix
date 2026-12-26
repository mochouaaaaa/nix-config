{ den, ... }:
{
  den.aspects.programs.desktop.email.selected = den.lib.mkSelector {
    path = "programs.desktop.email";
    choices = [
      "stamp"
      "thunderbird"
    ];
  };
}
