{ den, lib, ... }:
let
  common = import ./_common.nix { inherit den lib; };
  inherit (common) selectGroup rejects;
in
{
  selections =
    map (a: a.name) (selectGroup {
      enabled = [
        "nested.tool"
        "app"
        "nested.tool"
      ];
    }) == [
      "tool"
      "app"
    ];

  explicitClass =
    selectGroup {
      choices = [ "nixos" ];
      enabled = [ "nixos" ];
    } == [ { payload = { }; } ];

  functionLeaf =
    (
      (builtins.head (selectGroup {
        enabled = [ "parametric" ];
      }))
        { host.name = "box"; }
    ).name == "box";

  invalidGroup = rejects (selectGroup {
    path = [ "missing" ];
  });

  classGroup = rejects (selectGroup {
    path = [
      "group"
      "nixos"
    ];
  });

  emptyGroup = rejects (selectGroup {
    path = [ ];
  });

  invalidNames =
    lib.all
      (
        name:
        rejects (selectGroup {
          enabled = [ name ];
        })
      )
      [
        ""
        "nested..tool"
        "nested.scalar"
        "app.missing"
        "all"
        "selected"
        "settings"
        "includes"
        "nixos"
        "persist"
      ];

  invalidChoices =
    lib.all
      (
        name:
        rejects (selectGroup {
          choices = [ name ];
        })
      )
      [
        "missing"
        "nested.scalar"
        "nixos.payload"
        "persist.directories"
        "selected"
      ];

  notAllowed = rejects (selectGroup {
    choices = [ "app" ];
    enabled = [ "nested.tool" ];
  });
}
