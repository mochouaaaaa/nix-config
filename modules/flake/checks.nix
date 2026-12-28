{
  den,
  config,
  withSystem,
  lib,
  ...
}:
{
  flake.lib.denTests = lib.genAttrs config.systems (
    system: withSystem system ({ pkgs, ... }: import ../../tests/den { inherit den lib pkgs; })
  );

  # Host checks are emitted from Den's host scope, so host identity and system
  # come from the registered host instead of a parallel metadata output.
  den.default.checks =
    { host }:
    _:
    lib.optionalAttrs (host ? class) (
      withSystem host.system (
        { pkgs, ... }:
        let
          hostConfig = if host.intoAttr == [ ] then null else lib.getAttrFromPath host.intoAttr config.flake;
          microvmRunner =
            if hostConfig != null && hostConfig.config.system.build ? microvmRunner then
              builtins.unsafeDiscardStringContext hostConfig.config.system.build.microvmRunner.drvPath
            else
              null;
          hostDrvPath =
            if
              host.intoAttr == [ ]
              || !(builtins.elem host.class [
                "nixos"
                "darwin"
              ])
            then
              null
            else
              builtins.unsafeDiscardStringContext hostConfig.config.system.build.toplevel.drvPath;
        in
        {
          "${host.primaryUser}@${host.hostName}-evaluation" =
            pkgs.writeText
              "${lib.replaceStrings [ "@" ] [ "-" ] "${host.primaryUser}@${host.hostName}"}-evaluation.json"
              (
                builtins.toJSON {
                  inherit (host) name system class;
                  toplevel = hostDrvPath;
                  inherit microvmRunner;
                }
              );
        }
      )
    );

}
