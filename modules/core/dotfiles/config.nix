{ inputs, ... }:
{
  den.default.homeManager =
    {
      lib,
      config,
      ...
    }:
    {
      options.profiles = with lib; {
        localDotfiles = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Explicit target-machine dotfiles directory; file names come from the locked source.";
        };
        dotfiles = mkOption {
          type = types.path;
          apply = toString;
          default = inputs.dotfiles;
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
                  if config.profiles.localDotfiles != null then
                    config.lib.file.mkOutOfStoreSymlink "${config.profiles.localDotfiles}/${folderName}/${fileName}"
                  else if isStorePath then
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
