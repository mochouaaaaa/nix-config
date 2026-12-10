{
  config,
  den,
  lib,
  withSystem,
  ...
}:
let
  checkOnly = builtins.getEnv "NIX_CONFIG_CHECK" == "1";
in
{
  den.default.packages =
    { host }:
    _:
    lib.optionalAttrs
      (
        !checkOnly
        && host ? class
        && host.intoAttr != [ ]
        && host.class == "nixos"
        && !(host.wsl.enable or false)
      )
      (
        let
          system = (lib.getAttrFromPath host.intoAttr config.flake).config;
        in
        {
          "${host.primaryUser}@${host.hostName}-vm" =
            if system.microvm.guest.enable or false then
              system.system.build.microvmRunner
            else
              system.system.build.vm;
        }
      );

  den.aspects.packages.packages =
    { system, ... }:
    withSystem system (
      { pkgs, ... }: {
        mmdc = pkgs.writeShellApplication {
          name = "mmdc";
          runtimeInputs = [ pkgs.mermaid-cli ];
          text = ''
            exec ${pkgs.mermaid-cli}/bin/mmdc "$@"
          '';
        };

        default = pkgs.hello;
      }
    );

  den.schema.flake-system.includes = [ den.aspects.packages ];
}

# nix build .#hello
