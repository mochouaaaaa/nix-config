{
  den.aspects.macos.system.darwin = { host, lib, ... }: {
    networking = {
      computerName = lib.mkDefault host.hostName;
      knownNetworkServices = [
        "Wi-Fi"
        "Ethernet Adaptor"
        "Thunderbolt Ethernet"
        "Thunderbolt Bridge"
      ];
      dns = [
        "223.5.5.5"
        "2001:4860:4860::8888"
        "2606:4700:4700::1111"
      ];
    };
  };
}
