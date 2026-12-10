{ userName, ... }:
{
  host.desktop.session = "hyprland";
  ${userName}.homeManager = { pkgs, ... }: {
    services.ollama = {
      package = pkgs.ollama-rocm;
      acceleration = "rocm";
      environmentVariables.HSA_OVERRIDE_GFX_VERSION = "10.3.0";
    };
  };
  nixos = {
    zramSwap = {
      enable = true;
      algorithm = "zstd";
      priority = 50;
      memoryPercent = 40;
    };
  };
}
