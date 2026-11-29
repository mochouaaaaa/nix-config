{ den, ... }: {
  den.aspects = {
    desktop-common = {

      includes = with den.aspects; [
        core
        cli

        desktop-base
        desktop-hardware
        desktop-user

        hardware
        security
        desktop-security

        desktop-flatpak
        desktop-remote
        desktop-office
        desktop-notes
        desktop-networking
        desktop-media
        desktop-gaming
        (desktop-email { email = "evolution"; })
        desktop-audio
        desktop-api-clients
        desktop-database-cli

        (desktop-communication {
          communication = [
            "discord"
            "materialgram"
            "tencent"
          ];
        })
      ];

      nixos = _: { };
      homeManager = _: { };
    };
  };
}
