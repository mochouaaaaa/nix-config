{ den, ... }:
{
  den.aspects.programs.browsers.provides.firefox.includes = [
    (den.aspects.programs.browsers.gecko { browser = "firefox"; })
    ({ user }: {
      homeManager =
        { lib, ... }:
        let
          blockedTopSites = [
            # YouTube
            "26ubzfj7qt9/4dhodhka1q=="
            # Facebook
            "4gppjkxgzzxpvtueoal9ig=="
            # Wikipedia
            "ev8/wsslxhadrtl1gaxhug=="
            # Reddit
            "glv0ja2ryvgxkdp0i5qwva=="
            # Amazon
            "k00ilyscaeq8+beqv/3nuw=="
            # Twitter
            "t9njot5purhjsy8n038xga=="
          ];
        in
        {
          home.sessionVariables.BROWSER = "firefox";

          programs.firefox = {
            enable = true;
            languagePacks = [ "zh-CN" ];

            profiles.${user.userName} = {
              extensions.force = true;

              search.engines."Google Translate" = {
                urls = [
                  {
                    template = "https://translate.google.com/";
                    params = [
                      {
                        name = "sl";
                        value = "auto";
                      }
                      {
                        name = "tl";
                        value = "zh-CN";
                      }
                      {
                        name = "text";
                        value = "{searchTerms}";
                      }
                      {
                        name = "op";
                        value = "translate";
                      }
                    ];
                  }
                ];
                definedAliases = [ "@tr" ];
              };

              settings = {
                # Startup
                "browser.startup.homepage" = "about:home";
                "browser.startup.page" = 3;
                "browser.startup.homepage_override.mstone" = "ignore";
                "startup.homepage_override_url" = "";

                # First-run experience
                "browser.disableresetprompt" = true;
                "browser.download.panel.shown" = true;
                "browser.feeds.showfirstrunui" = false;
                "browser.messaging-system.whatsnewpanel.enabled" = false;
                "browser.rights.3.shown" = true;
                "browser.shell.checkdefaultbrowser" = false;
                "browser.shell.defaultbrowsercheckcount" = 1;
                "browser.uitour.enabled" = false;
                "trailhead.firstrun.didseeaboutwelcome" = true;

                # New tab
                "browser.newtabpage.activity-stream.showsponsoredtopsites" = false;
                "browser.newtabpage.activity-stream.improvesearch.topsitesearchshortcuts" = false;
                "browser.newtabpage.activity-stream.feeds.topsites" = false;
                "browser.newtabpage.blocked" = lib.genAttrs blockedTopSites (_: 1);
                "browser.topsites.contile.enabled" = false;
                "browser.tabs.drawInTitlebar" = true;
              };
            };
          };
        };
    })
  ];
}
