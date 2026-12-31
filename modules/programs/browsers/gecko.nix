{ den, lib, ... }:
{
  den.attributes.gecko-profile = {
    description = "Profile configuration shared by Gecko browsers.";
    type = lib.types.attrsOf lib.types.anything;
  };

  den.aspects.programs.browsers.gecko =
    { browser }:
    {
      includes = [
        den.aspects.programs.browsers.gecko-defaults
        den.aspects.programs.browsers.gecko-extensions
        ({ user }: {
          homeManager =
            {
              config,
              lib,
              pkgs,
              gecko-profile,
              ...
            }:
            {
              programs.${browser} = lib.mkIf config.programs.${browser}.enable {
                nativeMessagingHosts = [ pkgs.tridactyl-native ];
                profiles.${user.userName} = lib.mkMerge gecko-profile;
              };
            };
        })
      ];
    };

  den.aspects.programs.browsers.gecko-defaults.gecko-profile =
    { config, pkgs, ... }:
    let
      nixSearchEngine = name: template: alias: {
        ${name} = {
          urls = [
            {
              inherit template;
              params = [
                {
                  name = "channel";
                  value = "unstable";
                }
                {
                  name = "query";
                  value = "{searchTerms}";
                }
              ];
            }
          ];

          icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
          definedAliases = [ alias ];
        };
      };

      searchEngines = {
        "DuckDuckGo (no CSDN)" = {
          urls = [
            {
              template = "https://duckduckgo.com/";
              params = [
                {
                  name = "q";
                  value = "{searchTerms} -site:csdn.net";
                }
                {
                  name = "kl";
                  value = "sg-en";
                }
                {
                  name = "kp";
                  value = "-1";
                }
                {
                  name = "kae";
                  value = "-1";
                }
                {
                  name = "kac";
                  value = "1";
                }
              ];
            }
          ];
          icon = "https://duckduckgo.com/favicon.ico";
          definedAliases = [ "@ddg" ];
        };

        "Google (no CSDN)" = {
          urls = [
            {
              template = "https://www.google.com/search";
              params = [
                {
                  name = "q";
                  value = "{searchTerms} -site:csdn.net";
                }
              ];
            }
          ];
          icon = "https://www.google.com/favicon.ico";
          definedAliases = [ "@gg" ];
        };
        "NixOS Wiki" = {
          urls = [
            {
              template = "https://wiki.nixos.org/w/index.php?search={searchTerms}";
            }
          ];
          icon = "https://wiki.nixos.org/favicon.ico";
          definedAliases = [ "@nw" ];
        };

        "NUR" = {
          urls = [
            {
              template = "https://nur.nix-community.org/";
              params = [
                {
                  name = "query";
                  value = "{searchTerms}";
                }
              ];
            }
          ];
          icon = "https://nur.nix-community.org/images/logonur.png";
          definedAliases = [ "@nur" ];
        };

        "Nixpkgs PRs" = {
          urls = [
            {
              template = "https://nixpk.gs/pr-tracker.html?pr={searchTerms}";
            }
          ];
          icon = "https://nixos.org/favicon.png";
          definedAliases = [ "@npr" ];
        };

        GitHub = {
          urls = [
            {
              template = "https://github.com/search";
              params = [
                {
                  name = "q";
                  value = "{searchTerms}";
                }
              ];
            }
          ];
          icon = "https://github.com/favicon.ico";
          definedAliases = [ "@gh" ];
        };

        "baidu".metaData.hidden = true;
        "wikipedia".metaData.hidden = true;
        "bing".metaData.hidden = true;
        "google".metaData.hidden = true;
        "amazondotcom-us".metaData.hidden = true;
        "ebay".metaData.hidden = true;
      }
      // nixSearchEngine "Nix Packages" "https://search.nixos.org/packages" "@np"
      // nixSearchEngine "Nix Options" "https://search.nixos.org/options" "@no"
      // nixSearchEngine "homeManager Options" "https://home-manager-options.extranix.com" "@nh";
    in
    [
      {
        isDefault = true;

        settings = {
          # Locale
          "intl.locale.requested" = "zh-CN";
          "intl.multilingual.enabled" = true;
          "general.useragent.locale" = "zh-CN";

          # Bookmarks
          "browser.bookmarks.restore_default_bookmarks" = false;
          "browser.bookmarks.addedimportbutton" = true;

          # Downloads
          "browser.download.usedownloaddir" = false;

          # Tabs and navigation
          "browser.link.open_newwindow" = 3;
          "browser.tabs.loadInBackground" = true;
          "browser.tabs.warnOnClose" = false;
          "browser.tabs.hoverPreview.enabled" = true;

          # UI
          # Gecko DOM_VK_META matches Command on macOS and Super on Linux.
          "ui.key.accelKey" = 224;
          "browser.aboutConfig.showWarning" = false;
          "ui.key.textcontrol.prefer_native_key_bindings_over_builtin_shortcut" = false;
          "media.videocontrols.picture-in-picture.video-toggle.enabled" = true;

          # Swipe gestures
          "browser.gesture.swipe.left" = "";
          "browser.gesture.swipe.right" = "";

          # Extensions
          "extensions.autoDisableScopes" = 0;
          "extensions.quarantinedDomains.enabled" = true;

          # Fonts
          "font.name.serif.zh-CN" = config.profiles.fonts.serif or "Source Han Serif";
          "font.name.sans-serif.zh-CN" = config.profiles.fonts.default or "Monaco Nerd Font";
          "font.name.monospace.zh-CN" = config.profiles.fonts.monospace or "Maple Mono CN";

          # Network and DNS
          # Keep DNS lookups on the system resolver.
          "network.trr.mode" = 5;
          "network.trr.disable_public_resolvers" = true;
          "network.cookie.CHIPS.lastMigrateDatabase" = 2;
          "network.dns.disablePrefetch" = true;
          "network.http.speculative-parallel-limit" = 0;
          "network.prefetch-next" = false;
          "network.http.http3.enabled" = true;
          "network.socket.ip_addr_any.disabled" = false;

          # Privacy
          "privacy.resistFingerprinting" = false;
          "privacy.firstparty.isolate" = true;
          "network.cookie.cookieBehavior" = 5;
          "dom.battery.enabled" = false;
          "privacy.userContext.enabled" = true;
          "privacy.userContext.ui.enabled" = true;

          # Telemetry and studies
          "app.shield.optoutstudies.enabled" = false;
          "browser.discovery.enabled" = false;
          "browser.newtabpage.activity-stream.feeds.telemetry" = false;
          "browser.newtabpage.activity-stream.telemetry" = false;
          "browser.ping-centre.telemetry" = false;
          "datareporting.healthreport.service.enabled" = false;
          "datareporting.healthreport.uploadenabled" = false;
          "datareporting.policy.datasubmissionenabled" = false;
          "datareporting.sessions.current.clean" = true;
          "devtools.onboarding.telemetry.logged" = false;
          "toolkit.telemetry.archive.enabled" = false;
          "toolkit.telemetry.bhrping.enabled" = false;
          "toolkit.telemetry.enabled" = false;
          "toolkit.telemetry.firstshutdownping.enabled" = false;
          "toolkit.telemetry.hybridcontent.enabled" = false;
          "toolkit.telemetry.newprofileping.enabled" = false;
          "toolkit.telemetry.prompted" = 2;
          "toolkit.telemetry.rejected" = true;
          "toolkit.telemetry.reportingpolicy.firstrun" = false;
          "toolkit.telemetry.server" = "";
          "toolkit.telemetry.shutdownpingsender.enabled" = false;
          "toolkit.telemetry.unified" = false;
          "toolkit.telemetry.unifiedisoptin" = false;

          # Graphics
          "gfx.webrender.all" = true;
        };

        containersForce = true;
        containers = {
          nix = {
            id = 1;
            name = "nix";
            icon = "briefcase";
            color = "blue";
          };
          github = {
            id = 2;
            name = "github";
            icon = "cart";
            color = "pink";
          };
          llm = {
            id = 3;
            name = "llm";
            icon = "dollar";
            color = "red";
          };
        };

        handlers = {
          mimeTypes = {
            "application/pdf" = {
              action = 1;
            };
            "application/zip" = {
              action = 1;
            };
          };
        };

        search = {
          default = "DuckDuckGo (no CSDN)";
          force = true;
          engines = searchEngines;
          order = [
            "DuckDuckGo (no CSDN)"
            "Google (no CSDN)"
            "GitHub"
            "Nix Packages"
            "Nix Options"
          ];
        };
      }
    ];

  den.aspects.programs.browsers.gecko-defaults.tests =
    let
      inherit (den.lib.test) rejects evalAttribute;
    in
    {
      test-rejects-gecko-profile = {
        expr = rejects (evalAttribute "gecko-profile" [ ]);
        expected = true;
      };
    };
}
