{ den, ... }:
{
  den.aspects = {

    services.dns.configured =
      {
        enabled ? [ ],
        ...
      }:
      {
        includes = map (dns: den.aspects.services.dns.provides.${dns}) enabled;
      };

  };
}
