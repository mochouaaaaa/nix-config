{ inputs, ... }:
{
  den.default.os =
    { lib, options, ... }:
    lib.mkIf (options ? hjem) {
      # Keep Cargo.lock available during flake check --no-build.
      hjem.cli.package = lib.mkDefault (
        options.hjem.cli.package.default.overrideAttrs {
          src = "${inputs.hjem}/cli";
        }
      );
    };
}
