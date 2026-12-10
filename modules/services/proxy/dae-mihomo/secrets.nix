{ den, inputs, ... }:
{
  den.aspects.services.proxy.dae-mihomo.includes = [
    (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.security.agenix) {
      nixos.age.secrets.subscription.rekeyFile = "${inputs.mysecrets}/nixos/subscription.age";
    })
  ];
}
