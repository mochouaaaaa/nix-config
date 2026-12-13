{ den, ... }:
{
  # Selectable application groups. Callers pass aspect references directly,
  # e.g. `applications = with den.aspects.profiles.desktop.apps; [ inputs browsers ];`
  den.aspects.profiles.desktop.apps = with den.aspects; {
    browsers.includes = [
      (programs.browsers.selected {
        enabled = [
          "firefox"
          "zen"
        ];
      })
    ];
    communication.includes = [
      (programs.desktop.communication.selected {
        enabled = [
          "discord"
          "materialgram"
          "tencent"
        ];
      })
    ];
    inputs.includes = [
      (programs.input-methods.selected {
        enabled = [
          "xremap"
          "rime"
        ];
      })
    ];
    office.includes = [ programs.desktop.office ];
    notes.includes = [ programs.desktop.notes ];
    media.includes = [ programs.desktop.media ];
    audio.includes = [ programs.desktop.audio ];
    gaming.includes = [ programs.desktop.gaming ];
    remote.includes = [ programs.desktop.remote ];
    email.includes = [
      (programs.desktop.email.selected { enabled = [ "aerion" ]; })
    ];
    calendar.includes = [ programs.desktop.calendar ];
    api-clients.includes = [ programs.desktop.api-clients ];
    security.includes = [
      (programs.desktop.security.selected {
        enabled = [
          "authenticator"
          "bitwarden"
        ];
      })
    ];
    database =
      {
        databases ? [ ],
        ...
      }:
      {
        includes = [ (programs.desktop.database.selected { enabled = databases; }) ];
      };
    flatpak.includes = [ desktop.flatpak ];
    networking.includes = [
      (programs.desktop.networking.selected {
        enabled = [
          "openvpn"
          "wireshark"
        ];
      })
    ];
    utilities.includes = [ programs.desktop.utilities ];

    # Complete application sets used by profiles.workstation.full.
    full-linux.includes = with den.aspects.profiles.desktop.apps; [
      inputs
      browsers
      communication
      office
      notes
      media
      audio
      gaming
      remote
      email
      calendar
      api-clients
      security
      database
      flatpak
    ];
    full-darwin.includes = with den.aspects.profiles.desktop.apps; [
      darwin.inputs
      darwin.browsers
      darwin.media
      remote
      networking
      utilities
    ];

    # macOS variants of groups whose contents differ from Linux.
    darwin = {
      inputs.includes = [ programs.input-methods.rime ];
      browsers.includes = [ (programs.browsers.selected { enabled = [ "firefox" ]; }) ];
      media.includes = [
        programs.desktop.media.mpv
        programs.desktop.media.netease
      ];
    };
  };
}
