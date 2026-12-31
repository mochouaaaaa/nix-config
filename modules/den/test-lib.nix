{ den, lib, ... }:
{
  den.lib.test = {
    rejects = value: !(builtins.tryEval (builtins.deepSeq value true)).success;
    evalAttribute =
      name: value:
      (lib.evalModules {
        modules = [
          {
            options.value = lib.mkOption { inherit (builtins.getAttr name den.attributes) type; };
            config = { inherit value; };
          }
        ];
      }).config.value;
  };
}
