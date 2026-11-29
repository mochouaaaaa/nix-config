{ den, ... }:
{
  den.aspects.development.languages = { languages, ... }: {
    includes = [
      den.aspects.development-ides
    ]
    ++ map (language: den.aspects.development._.${language}) languages;
  };
}
