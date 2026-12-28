_: {
  den.aspects = {
    services.ollama = {
      vicinae-extensions = {
        name = "ollama-wordsmith";
        author = "AdityaZxxx";
        settings = {
          preferences = {
            ollamaUrl = "http://localhost:11434";
            defaultModel = "modelscope.cn/42ailab/TranslateGemma-4B-GGUF:Q8_0";
            targetLanguage = "Chinese";
            maxHistorySize = "50";
          };
          entrypoints.translate.alias = "ff";
        };
      };

      hmLinux =
        { pkgs, lib, ... }:
        {
          services.ollama = {
            enable = true;
            package = lib.mkDefault pkgs.ollama;
            acceleration = lib.mkDefault false;
          };
        };

      persistHome.directories = [ ".ollama" ];
    };
  };
}
