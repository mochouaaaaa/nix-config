{
  den,
  inputs,
  lib,
  ...
}:
{
  den.aspects.desktop.launcher.vicinae.tests =
    {
      homeConfig,
      system,
      ...
    }:
    let
      inherit (den.lib.test) rejects evalAttribute;
      typedExtension = evalAttribute "vicinae-extensions";
      installed = map toString homeConfig.programs.vicinae.extensions;
      packages = inputs.vicinae-extensions.packages.${system};
    in
    {
      test-vicinaeProviderPackages = {
        expr = lib.subtractLists installed (
          map toString [
            packages.github
            packages.nix
          ]
        );
        expected = [ ];
      };
      test-vicinaeUniquePackages = {
        expr = installed;
        expected = lib.unique installed;
      };
      test-vicinaeTypedDefaults = {
        expr = typedExtension {
          name = "firefox";
          author = "knoopx";
        };
        expected = {
          name = "firefox";
          author = "knoopx";
          settings = null;
        };
      };
      test-vicinaeTypedSettings = {
        expr =
          (typedExtension {
            name = "firefox";
            author = "knoopx";
            settings.preferences.profile_dir = "/test/firefox";
          }).settings;
        expected = {
          preferences.profile_dir = "/test/firefox";
        };
      };
      test-vicinaeTypedRejectsBadName = {
        expr = rejects (typedExtension {
          name = 7;
          author = "knoopx";
        });
        expected = true;
      };
      test-vicinaeTypedRequiresAuthor = {
        expr = rejects (typedExtension {
          name = "firefox";
        });
        expected = true;
      };
    };

}
