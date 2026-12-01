_:

{
  perSystem =
    { pkgs, ... }:
    {
      packages = {
        mmdc = pkgs.writeShellApplication {
          name = "mmdc";
          runtimeInputs = [ pkgs.mermaid-cli ];
          text = ''
            exec ${pkgs.mermaid-cli}/bin/mmdc "$@"
          '';
        };

        # 自定义包
        # my-app = pkgs.callPackage ../../pkgs/my-app { };

        default = pkgs.hello;
      };
    };
}

# nix build .#hello
