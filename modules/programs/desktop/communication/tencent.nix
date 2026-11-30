{
  den.aspects.communication.provides.tencent.homeManager =
    {
      pkgs,
      ...
    }:
    {
      home.packages = with pkgs; [
        fractal
        nur.repos.so1ve.dingtalk
        feishu
        wechat-uos
        wemeet
      ];
    };

  den.aspects.preservation.includes = [
    (
      { user }:
      {
        nixos =
          {
            lib,
            pkgs,
            config,
            ...
          }:
          let
            userName = user.userName;
            homePackages = config.home-manager.users.${userName}.home.packages or [ ];
          in
          {
            profiles.preservation.users.${userName}.directories =
              lib.optionals (lib.elem pkgs.fractal homePackages) [
                ".local/share/fractal"
                ".cache/fractal"
              ]
              ++ lib.optionals (pkgs ? qq && lib.elem pkgs.qq homePackages) [ ".config/QQ" ];
          };
      }
    )
  ];

}
