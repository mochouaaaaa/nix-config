{ lib, ... }:
{
  den.aspects.hardware.gpu.amd = {

    nixos = {
      hardware.amdgpu = {
        opencl.enable = lib.mkDefault true;
        initrd.enable = lib.mkDefault true;
        overdrive.enable = lib.mkDefault true;
      };
      services.xserver.videoDrivers = lib.mkDefault [ "amdgpu" ];
    };

    homeManager = { pkgs, ... }: {
      services.ollama = {
        package = pkgs.ollama-rocm;
        acceleration = "rocm";
      };
    };

  };
}
