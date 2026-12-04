{
  den.aspects.programs.desktop.communication.provides.tencent = {

    persistHome.directories = [
      ".local/share/fractal"
      ".cache/fractal"
    ];

    homeManager =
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
  };

}
