{
  den.aspects.programs.desktop.email.aerion = {
    persistHome.directories = [
      ".config/aerion"
      ".local/share/aerion"
    ];

    homeManager = { pkgs, ... }: {
      home.packages = [
        (pkgs.aerion.override {
          withOAuth = true;
        })
      ];
    };
  };
}
