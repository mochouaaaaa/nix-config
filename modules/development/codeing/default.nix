{ den, lib, ... }:
let
  clients = [
    "codex"
    "antigravity"
  ];
  selected = den.lib.mkSelector {
    path = "development.codeing";
    choices = clients;
  };
in
{
  den.aspects.development.codeing =
    lib.genAttrs clients (_: {
      includes = [ den.aspects.development.codeing.mcp ];
    })
    // {
      inherit selected;
      all = selected { enabled = clients; };
    };
}
