let
  # Keep config-dependent modules opaque to Den until the target module system evaluates them.
  collect = entries: {
    imports = map (entry: entry.module) entries;
  };
in
{
  den.quirks = {
    sopsNixos.description = "NixOS modules requiring SOPS.";
    sopsDarwin.description = "nix-darwin modules requiring SOPS.";
    sopsHome.description = "Home Manager modules requiring SOPS.";
    sopsHmLinux.description = "Linux-only Home Manager modules requiring SOPS.";
  };

  den.aspects.security.sops.collect = {
    nixos = { sopsNixos, ... }: collect sopsNixos;
    darwin = { sopsDarwin, ... }: collect sopsDarwin;
    homeManager = { sopsHome, ... }: collect sopsHome;
    hmLinux = { sopsHmLinux, ... }: collect sopsHmLinux;
  };
}
