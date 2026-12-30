{ lib, ... }:
let
  mkCpu =
    vendor: sensorModule:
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
            kernelModules = [
              kvmModule
              sensorModule
            ];
          };

          services.thermald.enable = lib.mkIf (vendor == "intel") (lib.mkDefault true);

          hardware.cpu.${vendor}.updateMicrocode =
            lib.mkDefault config.hardware.enableRedistributableFirmware;
        };
    };
in
{
  den.aspects.hardware.cpu.amd = mkCpu "amd" "k10temp";
  den.aspects.hardware.cpu.intel = mkCpu "intel" "coretemp";
}
