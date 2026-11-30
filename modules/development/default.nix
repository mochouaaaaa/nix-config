{ den, ... }:
{
  den.aspects.development.languages = { languages, ... }: {
    includes = map (language: den.aspects.development._.${language}) languages;
  };
}
