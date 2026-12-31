{ den, ... }:
{
  den.classes.treefmt = { };
  den.classes.pre-commit = { };

  den.policies.formatter-to-flake-parts = _: [
    (den.lib.policy.route {
      fromClass = "treefmt";
      intoClass = "flake-parts";
      path = [ "treefmt" ];
      adaptArgs = args: args.config.allModuleArgs;
    })
    (den.lib.policy.route {
      fromClass = "pre-commit";
      intoClass = "flake-parts";
      path = [ "pre-commit" ];
      adaptArgs = args: args.config.allModuleArgs;
    })
  ];
  den.schema.flake-parts.includes = [ den.policies.formatter-to-flake-parts ];
}
