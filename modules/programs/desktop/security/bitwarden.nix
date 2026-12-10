{
  den.aspects.programs.desktop.security.bitwarden = {

    persistHome.directories = [
      {
        directory = ".config/Bitwarden";
        mode = "0700";
      }
    ];

    homeManager = { pkgs, ... }: {
      home.packages = [ pkgs.bitwarden-desktop ];

      programs.chromium.extensions = [
        { id = "nngceckbapebfimnlniiiahkandclblb"; }
      ];
    };

    gecko-profile = { pkgs, ... }: [
      {
        extensions = {
          packages = [ pkgs.nur.repos.rycee.firefox-addons.bitwarden ];
          settings."{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
            force = true;
            permissions = [
              "<all_urls>"
              "*://*/*"
              "alarms"
              "clipboardRead"
              "clipboardWrite"
              "contextMenus"
              "idle"
              "storage"
              "tabs"
              "unlimitedStorage"
              "webNavigation"
              "webRequest"
              "webRequestBlocking"
              "notifications"
              "file:///*"
            ];
          };
        };
      }
    ];
  };

}
