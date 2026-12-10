{ den, ... }:
{
  # VS Code is installed outside Home Manager on Intel macOS.
  den.aspects.development.editors.vscode = {
    includes = [
      (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.profiles.desktop.session) {
        darwinApplications =
          { host, lib, ... }:
          lib.mkIf (host.system == "x86_64-darwin") {
            homebrew.casks = [ "visual-studio-code" ];
          };
      })
    ];

    hmDarwin =
      { lib, pkgs, ... }:
      lib.mkIf (pkgs.stdenv.hostPlatform.system == "x86_64-darwin") {
        programs.vscode.package = null;
      };
  };
}
