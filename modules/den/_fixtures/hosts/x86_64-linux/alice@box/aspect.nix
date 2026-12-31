{
  userName,
  hostName,
  optional ? true,
}:
{
  host.settings.enabled = optional;
  ${userName}.homeManager.example = userName;
  nixos.example = hostName;
}
