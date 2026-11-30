{
  den.aspects.darwin.includes = [
    ({ user }: {
      homeManager =
        {
          pkgs,
          ...
        }:
        {
          home.file."Library/Application Support/Firefox/Profiles/${user.userName}/chrome".source =
            let
              themes = pkgs.stdenv.mkDerivation {
                name = "firefox-themes";
                src = pkgs.fetchFromGitHub {
                  owner = "AdamXweb";
                  repo = "WhiteSurFirefoxThemeMacOS";
                  tag = "v1.6.2";
                  hash = "sha256-fmw4fwgF16q5V8fwZl8S7/+X9IwkGLeWRxwCrPpVp80=";
                };
                installPhase = ''
                  mkdir -p $out/share/mozilla/firefox/firefox-themes
                  cp -rf chrome $out/share/mozilla/firefox/firefox-themes
                '';
              };
            in
            "${themes}/share/mozilla/firefox/firefox-themes/chrome";

          programs.firefox = {
            package = pkgs.firefox-bin;
            profiles."${user.userName}" = {
              isDefault = true;
              settings = {
                "browser.uidensity" = 0;
              };
            };
          };
        };
    })
  ];
}
