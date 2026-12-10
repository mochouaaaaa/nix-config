{ den, ... }:
{
  den.aspects = {

    services.dns.selected =
      {
        enabled ? [ ],
        ...
      }:
      {
        includes = map (dns: den.aspects.services.dns.${dns}) enabled;
      };

  };
}
