{ den, ... }:
{
  den.aspects = {

    programs.input-methods.selected = { enabled, ... }: {
      includes = map (inputMethod: den.aspects.programs.input-methods.${inputMethod}) enabled;
    };

  };
}
