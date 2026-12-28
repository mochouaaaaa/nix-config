{ lib, ... }:
let
  # Keep config-dependent modules opaque to Den until the target module system evaluates them.
  moduleEntry = lib.types.submodule {
    options.module = lib.mkOption {
      type = lib.types.deferredModule;
      description = "Module contributed to the target SOPS-enabled module system.";
    };
  };

  collect = entries: {
    imports = map (entry: entry.module) entries;
  };
in
{
  den.attributes = {
    sopsNixos = {
      description = "NixOS modules requiring SOPS.";
      type = moduleEntry;
    };
    sopsDarwin = {
      description = "nix-darwin modules requiring SOPS.";
      type = moduleEntry;
    };
    sopsHome = {
      description = "Home Manager modules requiring SOPS.";
      type = moduleEntry;
    };
    sopsHmLinux = {
      description = "Linux-only Home Manager modules requiring SOPS.";
      type = moduleEntry;
    };
  };

  den.aspects.security.sops.collect = {
    nixos = { sopsNixos, ... }: collect sopsNixos;
    darwin = { sopsDarwin, ... }: collect sopsDarwin;
    homeManager = { sopsHome, ... }: collect sopsHome;
    hmLinux = { sopsHmLinux, ... }: collect sopsHmLinux;
  };
}
