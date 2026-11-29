# Desktop 模块 Flowchart 引用连接图

分析分支：`feat/flake-aspects-dependencies`

本文件以 Mermaid `flowchart` 展示 `modules/desktop` 的模块引用和组合关系。图中刻意区分：

- **实线**：源码中明确声明的 Aspect `includes` / 组合关系。
- **虚线**：同一 Aspect 的配置贡献、动态选择、平台模块导入或配置数据关联；不代表 `includes`。
- **分组框**：文件所在功能域，不代表 Nix 模块依赖。

## 1. Desktop 全局引用关系

```mermaid
flowchart TD
  subgraph ENTRY["模块装载"]
    FLAKE["flake.nix"]
    TREE["inputs.import-tree ./modules"]
    FLAKE --> TREE
  end

  subgraph BASE["公共桌面基础"]
    BASE_ASPECT["desktop-base"]
    COMMON_ASPECT["desktop-common"]
    USER_ASPECT["desktop-user"]
    APPS_ASPECT["desktop-default-apps"]
    KEYRING["desktop.provides.keyring"]
    NAUTILUS["desktop.nautilus"]
    FLATPAK["desktop-flatpak"]
  end

  subgraph PROVIDERS["可复用组件 Provider"]
    NOCTALIA["desktop-shell.provides.noctalia"]
    VICINAE["launcher.provides.vicinae"]
  end

  subgraph SESSIONS["桌面会话"]
    HYPR["desktop-hyprland"]
    NIRI["desktop-niri"]
    UMBRIEL["desktop-umbriel"]
    KDE["desktop-kde"]
    COSMIC["desktop-cosmic"]
  end

  subgraph DM["显示管理器"]
    DM_ROOT["display-managers"]
    DM_NOCTALIA["display-managers.provides.noctalia"]
  end

  TREE -. "自动装载定义文件" .-> BASE_ASPECT
  TREE -. "自动装载定义文件" .-> COMMON_ASPECT
  TREE -. "自动装载定义文件" .-> USER_ASPECT
  TREE -. "自动装载定义文件" .-> PROVIDERS
  TREE -. "自动装载定义文件" .-> SESSIONS
  TREE -. "自动装载定义文件" .-> DM

  HYPR -->|"includes"| NOCTALIA
  NIRI -->|"includes"| NOCTALIA
  UMBRIEL -->|"includes"| NOCTALIA

  HYPR -->|"includes"| APPS_ASPECT
  NIRI -->|"includes"| APPS_ASPECT
  KDE -->|"includes"| APPS_ASPECT

  HYPR -->|"includes"| KEYRING
  NIRI -->|"includes"| KEYRING
  HYPR -->|"includes"| NAUTILUS
  NIRI -->|"includes"| NAUTILUS

  DM_ROOT -. "按 dm 参数动态选择" .-> DM_NOCTALIA
  USER_ASPECT -. "默认 greeter 选择" .-> DM_NOCTALIA
  BASE_ASPECT -. "同一 Aspect 的模块贡献" .- HYPR
  BASE_ASPECT -. "同一 Aspect 的模块贡献" .- NIRI
  BASE_ASPECT -. "同一 Aspect 的模块贡献" .- UMBRIEL
  BASE_ASPECT -. "同一 Aspect 的模块贡献" .- KDE
  BASE_ASPECT -. "同一 Aspect 的模块贡献" .- COSMIC
  COMMON_ASPECT -. "公共配置贡献" .- HYPR
  COMMON_ASPECT -. "公共配置贡献" .- NIRI
```

## 2. common 文件到 Aspect 的连接

```mermaid
flowchart LR
  subgraph FILES["modules/desktop/common"]
    B["base.nix"]
    G["graphics.nix"]
    HM["home-manager.nix"]
    M["misc.nix"]
    P["power.nix"]
    U["uwsm.nix"]
    X["xserver.nix"]
    A["accounts-daemon.nix"]
    AP["appearance.nix"]
    C["cursor.nix"]
    XDG["xdg.nix"]
    USR["user.nix"]
    MP["mpris.nix"]
    DA["default-apps.nix"]
    KR["keyring.nix"]
    NA["nautilus.nix"]
  end

  subgraph ASPECTS["目标 Aspect"]
    DB["desktop-base.nixos"]
    DC["desktop-common.nixos"]
    DU["desktop-user.homeManager"]
    DDA["desktop-default-apps.homeManager"]
    DKR["desktop.provides.keyring"]
    DNA["desktop.nautilus.nixos"]
  end

  B --> DB
  G --> DB
  HM --> DB
  M --> DB
  P --> DB
  U --> DB
  X --> DB
  A --> DC
  AP --> DU
  C --> DU
  XDG --> DU
  USR --> DU
  MP --> DU
  DA --> DDA
  KR --> DKR
  NA --> DNA
```

## 3. 会话与 Provider 的 includes 连接

```mermaid
flowchart TB
  subgraph PROVIDERS["Provider / 公共能力"]
    NOCT["desktop-shell.provides.noctalia"]
    DEFAULTS["desktop-default-apps"]
    KEYRING["desktop.provides.keyring"]
    NAUTILUS["desktop.nautilus"]
  end

  subgraph SESSION["Session Aspect"]
    HYPR["desktop-hyprland"]
    NIRI["desktop-niri"]
    UMBRIEL["desktop-umbriel"]
    KDE["desktop-kde"]
    COSMIC["desktop-cosmic"]
  end

  HYPR -->|"includes"| NOCT
  NIRI -->|"includes"| NOCT
  UMBRIEL -->|"includes"| NOCT

  HYPR -->|"includes"| DEFAULTS
  NIRI -->|"includes"| DEFAULTS
  KDE -->|"includes"| DEFAULTS

  HYPR -->|"includes"| KEYRING
  NIRI -->|"includes"| KEYRING
  HYPR -->|"includes"| NAUTILUS
  NIRI -->|"includes"| NAUTILUS
```

## 4. 会话文件与平台模块

```mermaid
flowchart LR
  subgraph HYPRLAND["Hyprland"]
    HN["sessions/hyprland/nixos.nix"]
    HH["sessions/hyprland/home-manager.nix"]
    HN --> H["desktop-hyprland.nixos"]
    HH --> HHM["desktop-hyprland.homeManager"]
  end

  subgraph NIRI["Niri"]
    NN["sessions/niri/nixos.nix"]
    NH["sessions/niri/home-manager.nix"]
    NC["sessions/niri/config/*.nix"]
    NN --> N["desktop-niri.nixos"]
    NH --> NHM["desktop-niri.homeManager"]
    NC -. "配置贡献" .-> NHM
  end

  subgraph UMBRIEL["Umbriel"]
    UN["sessions/umbriel/nixos.nix"]
    UH["sessions/umbriel/home-manager.nix"]
    UC["sessions/umbriel/config/*.nix"]
    UN --> U["desktop-umbriel.nixos"]
    UH --> UHM["desktop-umbriel.homeManager"]
    UC -. "配置贡献" .-> UHM
  end

  subgraph KDE["KDE"]
    KN["sessions/kde/nixos.nix"]
    KH["sessions/kde/home-manager.nix"]
    KF["sessions/kde/fonts.nix"]
    KN --> K["desktop-kde.nixos"]
    KH --> KHM["desktop-kde.homeManager"]
    KF -. "配置贡献" .-> KHM
  end

  subgraph COSMIC["COSMIC"]
    CN["sessions/cosmic/nixos.nix"]
    CH["sessions/cosmic/home-manager.nix"]
    CC["sessions/cosmic/config/*.nix"]
    CN --> C["desktop-cosmic.nixos"]
    CH --> CHM["desktop-cosmic.homeManager"]
    CC -. "配置贡献" .-> CHM
  end
```

## 5. Launcher / Vicinae 连接

```mermaid
flowchart TD
  ROOT["launcher/default.nix"]
  PARAM["launchers 参数"]
  SELECT["launcher._.${launcher} 动态选择"]
  ROOT --> PARAM --> SELECT

  subgraph VICI["Vicinae Provider"]
    CFG["vicinae/config.nix"]
    CLASH["extensions/clash.nix"]
    GITHUB["extensions/github.nix"]
    NIX["extensions/nix.nix"]
    OLLAMA["extensions/ollama.nix"]
    VP["launcher.provides.vicinae.homeManager"]
    CFG --> VP
    CLASH --> VP
    GITHUB --> VP
    NIX --> VP
    OLLAMA --> VP
  end

  subgraph SESSION_CONFIG["会话专属配置"]
    HY["vicinae/desktop/hyprland.nix"]
    NI["vicinae/desktop/niri.nix"]
    UM["vicinae/desktop/umbriel.nix"]
    H["desktop-hyprland.homeManager"]
    N["desktop-niri.homeManager"]
    U["desktop-umbriel.homeManager"]
    HY -. "会话快捷键/规则" .-> H
    NI -. "会话快捷键/规则" .-> N
    UM -. "会话快捷键/规则" .-> U
  end

  SELECT -. "选择 provider Aspect" .-> VP
```

## 6. 外部 Nix 模块 / 包依赖

```mermaid
flowchart LR
  subgraph DESKTOP["Desktop 文件"]
    FP["flatpak.nix"]
    COS["sessions/cosmic/home-manager.nix"]
    KDE["sessions/kde/home-manager.nix"]
    HY["sessions/hyprland/nixos.nix"]
    HYHM["sessions/hyprland/home-manager.nix"]
    UM["sessions/umbriel/home-manager.nix"]
    VIC["components/launcher/vicinae/config.nix"]
  end

  subgraph INPUTS["Flake Inputs"]
    NF["nix-flatpak"]
    CM["cosmic-manager"]
    PM["plasma-manager"]
    HI["hyprland"]
    HC["hyprcapture"]
    LU["luciole"]
    VE["vicinae-extensions"]
  end

  FP -->|"homeManagerModules.nix-flatpak"| NF
  COS -->|"homeManagerModules.cosmic-manager"| CM
  KDE -->|"homeModules.plasma-manager"| PM
  HY -->|"packages"| HI
  HYHM -->|"packages"| HC
  UM -->|"homeModules.default"| LU
  VIC -->|"packages"| VE
```

## 7. 阅读图时的边界说明

1. `import-tree` 自动导入模块文件，不等同于 Aspect `includes`。因此图中将文件装载画成虚线。
2. 同一个 Aspect 可以由多个文件分别贡献配置；这类“多个文件写入同一 Aspect”不是文件之间的依赖。
3. `includes` 才表示明确的 Aspect 组合。动态选择（例如 `dm`、`launchers`）单独标识，不能理解成所有候选项都会启用。
4. `preservation.nixos` 是横切配置贡献，不应画成桌面会话之间的依赖。
5. 对 `config.programs.*` 等选项的读取属于配置数据依赖，不属于模块 `imports` 或 Aspect `includes`。
