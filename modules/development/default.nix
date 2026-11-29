{ den, ... }:
{
  den.aspects = {

    developments-languages = { languages, ... }: {
      includes = [
        den.aspects.development-ides
      ]
      ++ map (language: den.aspects.development._.${language}) languages;
    };

  };
}
