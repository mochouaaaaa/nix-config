_:

let
  mylibModule = { lib, ... }: {
    _module.args.mylib = import ../../../lib { inherit lib; };
  };
in
{
  den.default.includes = [
    {
      os = mylibModule;
      hjem = mylibModule;
      homeManager = { config, lib, ... }: {
        _module.args.mylib = import ../../../lib {
          inherit lib;
          hmLib = config.lib;
        };
      };
    }
  ];
}
