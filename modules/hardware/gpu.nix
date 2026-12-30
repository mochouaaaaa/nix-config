{ lib, ... }:
{
  den.aspects.hardware.gpu = {

    nvidia = {
      nixos = {
        services.xserver.videoDrivers = lib.mkDefault [ "nvidia" ];
        hardware.graphics.enable = lib.mkDefault true;
        hardware.nvidia = {
          # The open kernel module supports Turing and newer GPUs.
          open = lib.mkDefault true;
          modesetting.enable = lib.mkDefault true;
        };
      };

      homeManager = { pkgs, ... }: {
        services.ollama = {
          package = pkgs.ollama-cuda;
          acceleration = "cuda";
        };
      };

    };

    intel.nixos = { pkgs, ... }: {
      hardware.graphics = {
        enable = lib.mkDefault true;
        extraPackages = [
          pkgs.intel-media-driver
          pkgs.vpl-gpu-rt
        ];
      };
    };

    amd = {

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

  };
}
