{ den, ... }:
{
  den.aspects.development.editors.vscode.includes = [
    den.aspects.editors.vscode
    den.aspects.editors._.vscode
  ];

  den.aspects.development.editors.vscode.provides.to-users.homeManager =
    { host, lib, ... }:
    let
      shouldEnable =
        host.hasAspect den.aspects.profiles.desktop.session
        || (host.wsl.enable or false)
        || host.hasAspect den.aspects.darwin;
    in
    lib.mkIf shouldEnable {
      programs.vscode.enable = true;
    };
}
