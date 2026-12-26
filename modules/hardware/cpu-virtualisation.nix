{ lib, ... }:
let
  mkCpu =
    vendor:
    let
      kvmModule = "kvm_${vendor}";
    in
    {
      nixos =
        { config, ... }:
        {
          boot = {
            extraModprobeConfig = ''
              options ${kvmModule} nested=1
              options kvm ignore_msrs=1 report_ignored_msrs=0
            '';
            kernelModules = [ kvmModule ];
          };

          hardware.cpu.${vendor}.updateMicrocode =
            lib.mkDefault config.hardware.enableRedistributableFirmware;
        };
    };
in
{
  den.aspects.hardware.cpu.amd = mkCpu "amd";
  den.aspects.hardware.cpu.intel = mkCpu "intel";
}
