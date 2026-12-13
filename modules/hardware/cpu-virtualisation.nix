{ den, lib, ... }:
let
  kvmModules = {
    amd = "kvm_amd";
    intel = "kvm_intel";
  };
in
{
  den.schema.host = {
    includes = [ den.aspects.hardware.cpu-virtualisation ];

    options.cpuVendor = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          "amd"
          "intel"
        ]
      );
      default = null;
      description = "CPU vendor used to select KVM, microcode, and AMDGPU defaults.";
    };
  };

  den.aspects.hardware.cpu-virtualisation =
    { host, ... }:
    let
      kvmModule = kvmModules.${host.cpuVendor};
    in
    lib.optionalAttrs (host.cpuVendor != null) {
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

          hardware.cpu.${host.cpuVendor}.updateMicrocode =
            lib.mkDefault config.hardware.enableRedistributableFirmware;
        };
    };
}
