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
    };
  };

  den.aspects.hardware.cpu-virtualisation =
    { host, ... }:
    lib.optionalAttrs (host.cpuVendor != null && builtins.hasAttr host.cpuVendor kvmModules) {
      nixos.boot.extraModprobeConfig = lib.concatStringsSep "\n" [
        "options ${kvmModules.${host.cpuVendor}} nested=1"
        "options kvm ignore_msrs=1 report_ignored_msrs=0"
      ];
    };
}
