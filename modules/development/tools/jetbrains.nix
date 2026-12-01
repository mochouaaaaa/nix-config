{
  den.aspects.development.ides = {

    persistHome.directories = [
      ".config/JetBrains"
      ".cache/JetBrains"
      ".local/share/JetBrains"
      ".config/.jetbra-free"
    ];

    homeManager = { inputs, pkgs, ... }: {
      home.packages = [
        inputs.mochou_nur.packages.${pkgs.stdenv.hostPlatform.system}.jetbra-free
      ];
    };
  };

}
