{ den, ... }: {
  den.aspects.development.editors.jetbrains = {

    persistHome.directories = [
      ".config/JetBrains"
      ".cache/JetBrains"
      ".local/share/JetBrains"
      ".config/.jetbra-free"
    ];

    homeManager =
      {
        host,
        lib,
        # pkgs,
        # inputs,

        jetbrains-pkgs,

        ...
      }:
      lib.mkIf (host.hasAspect den.aspects.profiles.desktop.session) {
        home.packages = lib.optionals ((lib.lists.length jetbrains-pkgs) > 0) jetbrains-pkgs;
        # [
        # inputs.mochou_nur.packages.${pkgs.stdenv.hostPlatform.system}.jetbra-free
        # ];
      };
  };
}
