{ inputs, ... }:
{
  flake-file.inputs.dotfiles = {
    url = "git+https://gh-proxy.com/https://github.com/mochouaaaaa/dotfile.git?ref=master&shallow=1";
    flake = false;
  };

  den.default.homeManager =
    {
      lib,
      config,
      myvars,
      ...
    }:
    {
      options.profiles = with lib; {
        dotfiles = mkOption {
          type = types.path;
          apply = toString;
          default =
            let
              localPath = "${config.xdg.configHome}/${myvars.dotfilePath}";
            in
            if builtins.pathExists localPath then
              localPath
            else
              builtins.warn "Local dotfiles unavailable at ${localPath}; falling back to flake input dotfiles. Use --impure to access local dotfiles." inputs.dotfiles;
        };

        dotfileLink = mkOption {
          default =
            folderName:
            let
              localPath = "${config.profiles.dotfiles}/${folderName}";
              inputPath = "${inputs.dotfiles}/${folderName}";
              dotfilesPath = if builtins.pathExists localPath then localPath else inputPath;
              isStorePath = lib.hasPrefix "${builtins.storeDir}/" dotfilesPath;
            in
            lib.mapAttrs' (
              fileName: _:
              lib.nameValuePair "${folderName}/${fileName}" {
                force = true;
                source = lib.mkForce (
                  if isStorePath then
                    "${dotfilesPath}/${fileName}"
                  else
                    config.lib.file.mkOutOfStoreSymlink "${dotfilesPath}/${fileName}"
                );
              }
            ) (builtins.readDir dotfilesPath);
        };
      };
    };
}
