{ den, ... }:
let
  choices = [
    "avahi"
    "ftp"
    "nginx"
    "ollama"
    "prometheus.node-exporter"
    "samba"
    "uptermd"
  ];
  selected = den.lib.mkSelector {
    path = "services";
    inherit choices;
  };
in
{
  den.aspects.services = {
    inherit selected;
    all = selected { enabled = choices; };
  };
}
