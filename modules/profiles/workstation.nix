{ den, lib, ... }:
{
  den.aspects.profiles.workstation = {
    # `applications`: explicit list of den.aspects.profiles.desktop.apps.* references.
    # `platformApps`: { nixos = [ ... ]; darwin = [ ... ]; } chosen by host class.
    # NixOS hosts may pass `desktop` to configure the session alongside the workstation apps.
    base =
      {
        applications ? null,
        platformApps ? null,
        desktop ? null,
        ...
      }:
      {
        includes = [
          den.aspects.profiles.cli.system
          den.aspects.programs.terminals.kitty
          # Single platform dispatch point.
          (
            { host, ... }:
            let
              apps =
                if applications != null then
                  { inherit applications; }
                else if platformApps != null then
                  { applications = platformApps.${host.class} or [ ]; }
                else
                  { };

              linuxApplications =
                apps.applications or (with den.aspects.profiles.desktop.apps; [
                  inputs
                  browsers
                ]);
            in
            {
              includes =
                if host.class == "darwin" then
                  assert lib.assertMsg (
                    desktop == null
                  ) "The workstation `desktop` settings apply only to NixOS hosts.";
                  [ (den.aspects.profiles.darwin.desktop apps) ]
                else
                  assert lib.assertMsg (
                    host.class == "nixos"
                  ) "The workstation profile does not support host class '${host.class}'.";
                  linuxApplications
                  ++ lib.optional (desktop != null) (den.aspects.profiles.desktop.configured desktop);
            }
          )
        ];
      };

    development =
      args@{
        languages ? den.lib.defaultLanguages,
        ...
      }:
      {
        includes = [
          (den.aspects.profiles.workstation.base (removeAttrs args [ "languages" ]))
          (den.aspects.profiles.development { inherit languages; })
        ];
      };

    full = args: {
      includes = [
        (den.aspects.profiles.workstation.development (
          {
            platformApps = with den.aspects.profiles.desktop.apps; {
              nixos = [ full-linux ];
              darwin = [ full-darwin ];
            };
          }
          // args
        ))
      ];
    };
  };
}
