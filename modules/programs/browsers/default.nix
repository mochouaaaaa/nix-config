{ den, ... }:
{
  den.aspects.programs.browsers.selected = den.lib.mkSelector {
    path = "programs.browsers";
    choices = [
      "chromium"
      "firefox"
      "zen"
    ];
  };
}
