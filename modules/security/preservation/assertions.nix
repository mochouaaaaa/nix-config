{ den, ... }:
{

  den.aspects = {

    core = {
      includes = [ den.aspects.assertions ];
      nixos = { };
    };

    assertions.nixos =
      { config, lib, ... }:
      let
        hasTmpfs = lib.any (fs: fs.fsType == "tmpfs") (lib.attrValues config.fileSystems);

        hasPreservationNode = lib.hasAttrByPath [ "preservation" "enable" ] config;
        hasPreservation = hasPreservationNode && config.preservation.enable;
      in
      {
        assertions = [
          {
            assertion = hasTmpfs == hasPreservation;

            message = ''
              NixOS filesystem and preservation configuration mismatch.

              Detected tmpfs: ${if hasTmpfs then "yes" else "no"}
              Preservation enabled: ${if hasPreservation then "yes" else "no"}

              Requirements:
                - If tmpfs exists, include den.aspects.preservation in the host aspect.
                - If tmpfs does not exist, omit den.aspects.preservation from the host aspect.
            '';
          }
        ];
      };
  };

}
