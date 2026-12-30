{ den, lib, ... }:
let
  common = import ./_common.nix { inherit den lib; };
  inherit (common) settings flag rejects;
in
{
  rootNames =
    (settings {
      nixos.settings.ok = flag;
      persist.settings.ok = flag;
    }) == {
      nixos.ok = true;
      persist.ok = true;
    };

  nested =
    (settings {
      group.app.settings = {
        options.ok = flag;
        config.ok = false;
      };
    }).group.app.ok == false;

  payloads =
    settings {
      group = {
        nixos.settings.cores = 2;
        persist.settings.label = "data";
      };
    } == { };

  classConflict = rejects (settings {
    group.nixos.settings.ok = flag;
  });

  attributeConflict = rejects (settings {
    group.persist.settings.options.ok = flag;
  });

  importConflict = rejects (settings {
    group.persist.settings.imports = [ { options.ok = flag; } ];
  });

  functionImportConflict = rejects (settings {
    group.persist.settings.imports = [ (_: { options.ok = flag; }) ];
  });

  functionImportOutsideReservedKey =
    (settings { group.app.settings.imports = [ (_: { options.ok = flag; }) ]; }).group.app.ok;

  childConflict = rejects (settings {
    group.settings.app = flag;
    group.app.settings.ok = flag;
  });

  invalidSettings = rejects (settings {
    group.settings = false;
  });
}
