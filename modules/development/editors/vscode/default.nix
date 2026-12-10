{ den, ... }:
{
  den.aspects.development.editors.vscode = {
    includes = [
      (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.profiles.desktop.session) {
        homeManager.programs.vscode.enable = true;
      })
      (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.profiles.wsl.base) {
        homeManager.programs.vscode.enable = true;
        hmLinux.programs.vscode.package = null;
      })
    ];
  };
}
