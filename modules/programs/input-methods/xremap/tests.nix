{ den, lib, ... }: {
  den.aspects.programs.input-methods.xremap.tests =
    {
      host ? null,
      hostConfig,
      homeConfig,
      ...
    }:
    let
      inherit (den.lib.test) rejects evalAttribute;
      userName = homeConfig.home.username;
    in
    {
      test-rejects-xremap-shortcuts = {
        expr = rejects (
          evalAttribute "xremap-shortcuts" {
            "SUPER-c" = 1;
          }
        );
        expected = true;
      };
    }
    // lib.optionalAttrs (host != null && host.class == "nixos" && hostConfig != null) {
      test-xremap-uinput-enabled = {
        expr = hostConfig.hardware.uinput.enable;
        expected = true;
      };
      test-xremap-user-groups = {
        expr = lib.subtractLists hostConfig.users.users.${userName}.extraGroups [
          "input"
          "uinput"
        ];
        expected = [ ];
      };
      test-xremap-home-service = {
        expr = homeConfig.services.xremap.enable;
        expected = true;
      };
    };
}
