{ den, ... }:
{
  den.aspects = {

    programs.input-methods.configured = { inputMethods, ... }: {
      includes = map (
        inputMethod: den.aspects.programs.input-methods.provides.${inputMethod}
      ) inputMethods;
    };

  };
}
