{
  flake.aspects = { aspects, ... }: {
    desktop-programs.provides.configured =
      {
        browsers,
        security,
        communication,
        email,
        databases,
        networking,
      }:
      {
        includes = [
          aspects.desktop-api-clients
          (aspects.desktop-browsers._.configured { inherit browsers; })
          aspects.desktop-audio
          (aspects.desktop-security._.configured { inherit security; })
          (aspects.desktop-communication._.configured { inherit communication; })
          (aspects.desktop-email._.configured { inherit email; })
          aspects.desktop-media
          aspects.desktop-notes
          aspects.desktop-remote
          aspects.desktop-office
          (aspects.desktop-database._.configured { inherit databases; })
          (aspects.desktop-networking._.configured { inherit networking; })
        ];

        nixos = _: { };
        homeManager = _: { };
      };
  };
}
