{ den, ... }:
{
  # Language aspects collect editor support; editors decide whether a GUI is available.
  den.aspects.profiles.development =
    {
      languages ? [
        "nix"
        "go"
        "python"
        "rust"
        "node"
      ],
      ...
    }:
    {
      includes = [
        den.aspects.profiles.cli.development
        (den.aspects.development.languages.selected { inherit languages; })
      ];
    };
}
