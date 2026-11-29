{ den, ... }:
{
  den.aspects = {

    inputs = { inputs, ... }: {
      includes = map (input: den.aspects.inputs._.${input}) inputs;
    };

  };
}
