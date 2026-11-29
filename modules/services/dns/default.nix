{ den, ... }:
{
  den.aspects = {

    services-dns =
      {
        enabled ? [ ],
        ...
      }:
      {
        includes = map (dns: den.aspects.services-dns._.${dns}) enabled;
      };

  };
}
