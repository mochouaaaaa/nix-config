{ den, ... }:
{
  # Language aspects collect editor support; editors decide whether a GUI is available.
  den.aspects.profiles.development =
    {
      languages ? den.lib.defaultLanguages,
      ...
    }:
    {
      includes = [
        den.aspects.profiles.cli.development
        (den.aspects.development.languages.selected { inherit languages; })
      ];
    };
}
