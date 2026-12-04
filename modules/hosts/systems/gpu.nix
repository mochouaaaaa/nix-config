{ den, lib, ... }:
let
  kvmModules = {
    amd = "kvm_amd";
    intel = "kvm_intel";
  };
in
{
  den.schema.host = {
    includes = [ den.aspects.hardware.gpu ];

    options.gpu = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
    };
  };

  den.aspects.hardware.gpu =
    { host, ... }:
    lib.optionalAttrs (host.gpu != null && builtins.hasAttr host.gpu kvmModules) {
      nixos.boot.extraModprobeConfig = lib.concatStringsSep "\n" [
        "options ${kvmModules.${host.gpu}} nested=1"
        "options kvm ignore_msrs=1 report_ignored_msrs=0"
      ];
    };
}
