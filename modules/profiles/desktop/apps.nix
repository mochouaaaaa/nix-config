{ den, ... }: {
  den.aspects.profiles.desktop.apps.selected =
    {
      enabled ? [ ],
      ...
    }:
    {
      includes = map (name: den.aspects.profiles.desktop.apps.${name}) enabled;
    };

  den.aspects.profiles.desktop.apps.browsers = {
    includes = [
      (den.aspects.programs.browsers.configured { browsers = [ "firefox" ]; })
    ];
  };

  den.aspects.profiles.desktop.apps.communication = {
    includes = [
      (den.aspects.programs.desktop.communication.configured {
        communication = [
          "discord"
          "materialgram"
          "tencent"
        ];
      })
    ];
  };

  den.aspects.profiles.desktop.apps.inputs = {
    includes = [
      (den.aspects.programs.input-methods.configured {
        inputMethods = [
          "xremap"
          "rime"
        ];
      })
    ];
  };

  den.aspects.profiles.desktop.apps.office = {
    includes = [ den.aspects.programs.desktop.office ];
  };

  den.aspects.profiles.desktop.apps.notes = {
    includes = [ den.aspects.programs.desktop.notes ];
  };

  den.aspects.profiles.desktop.apps.media = {
    includes = [ den.aspects.programs.desktop.media ];
  };

  den.aspects.profiles.desktop.apps.audio = {
    includes = [ den.aspects.programs.desktop.audio ];
  };

  den.aspects.profiles.desktop.apps.gaming = {
    includes = [ den.aspects.programs.desktop.gaming ];
  };

  den.aspects.profiles.desktop.apps.remote = {
    includes = [ den.aspects.programs.desktop.remote ];
  };

  den.aspects.profiles.desktop.apps.email = {
    includes = [
      (den.aspects.programs.desktop.email.configured { email = "evolution"; })
    ];
  };

  den.aspects.profiles.desktop.apps.api-clients = {
    includes = [ den.aspects.programs.desktop.api-clients ];
  };

  den.aspects.profiles.desktop.apps.security = {
    includes = [
      (den.aspects.programs.desktop.security.configured {
        security = [
          "authenticator"
          "bitwarden"
        ];
      })
    ];
  };

  den.aspects.profiles.desktop.apps.database =
    {
      databases ? [ ],
      ...
    }:
    {
      includes = [
        (den.aspects.programs.desktop.database.configured { inherit databases; })
      ];
    };

  den.aspects.profiles.desktop.apps.flatpak = {
    includes = [ den.aspects.desktop.flatpak ];
  };

  den.aspects.profiles.desktop.full = {
    includes = [
      den.aspects.profiles.desktop.base
      den.aspects.profiles.desktop.apps.inputs
      den.aspects.profiles.desktop.apps.browsers
      den.aspects.profiles.desktop.apps.communication
      den.aspects.profiles.desktop.apps.office
      den.aspects.profiles.desktop.apps.notes
      den.aspects.profiles.desktop.apps.media
      den.aspects.profiles.desktop.apps.audio
      den.aspects.profiles.desktop.apps.gaming
      den.aspects.profiles.desktop.apps.remote
      den.aspects.profiles.desktop.apps.email
      den.aspects.profiles.desktop.apps.api-clients
      den.aspects.profiles.desktop.apps.security
      den.aspects.profiles.desktop.apps.database
      den.aspects.profiles.desktop.apps.flatpak
    ];
  };
}
