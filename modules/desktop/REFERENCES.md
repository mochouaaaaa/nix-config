# Desktop 模块引用图

> 分析基准：`feat/flake-aspects-dependencies` 分支。  
> 本文描述 `modules/desktop/` 中声明的 Den Aspect、显式 `includes`、动态 Aspect 选择，以及平台模块/外部模块导入。目录层级只表示文件组织，不等同于模块依赖。

## 1. 装载入口

```mermaid
flowchart TD
  F["flake.nix"] --> I["inputs.import-tree ./modules"]
  I --> D["modules/desktop/**/*.nix"]
  I --> H["hosts / 其他 modules"]
  H --> HA["Host Aspect 与平台 imports"]
  HA --> DEN["Den Aspect 合成"]
  D --> DEN
  DEN --> N["NixOS 模块"]
  DEN --> HM["Home Manager 模块"]
  DEN --> P["preservation.nixos"]
```

`flake.nix` 通过 `inputs.import-tree ./modules` 装载模块树；Desktop 文件因此是自动导入的模块定义，不应把目录名理解为自动的 Aspect 继承关系。真正的组合关系来自 `den.aspects.*`、`includes` 和 Host/配置中对 Aspect 的选择。

## 2. Desktop Aspect 组合图

实线表示代码中可见的显式 `includes`；虚线表示动态选择或需要 Host/配置提供参数的边。

```mermaid
flowchart TD
  subgraph Common["通用 Aspect / 横切能力"]
    DB["desktop.base"]
    DC["desktop.base"]
    DU["desktop.user"]
    DK["desktop.provides.keyring"]
    DN["desktop.nautilus"]
    DDA["desktop-default-apps"]
    DFL["desktop.flatpak"]
    PRES["preservation.nixos"]
  end

  subgraph Sessions["桌面会话 Aspect"]
    HY["desktop.sessions.hyprland"]
    NI["desktop.sessions.niri"]
    UM["desktop.sessions.umbriel"]
    KDE["desktop.sessions.kde"]
    COS["desktop.sessions.cosmic"]
  end

  subgraph Components["可复用组件"]
    NS["desktop-shell.provides.noctalia"]
    VC["launcher.provides.vicinae"]
  end

  subgraph Display["显示管理器"]
    DM["display-managers"]
    NO["display-managers.provides.noctalia"]
  end

  HY --> NS
  HY --> DDA
  NI --> NS
  NI --> DDA
  UM --> NS
  KDE --> DDA

  HY --> DN
  NI --> DN
  HY --> DK
  NI --> DK

  DM -. "dm 动态选择" .-> NO
  DU -. "默认选择 noctalia" .-> NO
  VC -. "launchers 动态选择" .-> LA["launcher._.<name>"]

  DB -. "公共配置归属" .-> HY
  DB -. "公共配置归属" .-> NI
  DB -. "公共配置归属" .-> UM
  DB -. "公共配置归属" .-> KDE
  DC -. "公共服务" .-> HY
  DC -. "公共服务" .-> NI
  PRES -. "条件保留规则" .-> DFL
  PRES -. "条件保留规则" .-> NS
  PRES -. "条件保留规则" .-> VC
```

注意：图中的 `desktop.base`、`desktop.base`、`desktop.user` 是多个文件共同向同一 Aspect 写入配置，不代表它们通过 `includes` 自动继承到每个会话。它们是否生效取决于 Host/用户最终选择的 Aspect 集合及 Den 的组合配置。

## 3. 文件到 Aspect 的映射

### common

| 文件 | 声明/修改的 Aspect | 作用 |
|---|---|---|
| `common/base.nix` | `desktop.base.nixos` | geoclue、UWSM、portal 基础设施 |
| `common/graphics.nix` | `desktop.base.nixos` | Ozone/图形支持 |
| `common/home-manager.nix` | `desktop.base.nixos` | HM 用户包路径链接 |
| `common/misc.nix` | `desktop.base.nixos` | 打印、uinput |
| `common/power.nix` | `desktop.base.nixos` | sysprof、power-profiles-daemon、upower |
| `common/uwsm.nix` | `desktop.base.nixos` | UWSM |
| `common/xserver.nix` | `desktop.base.nixos` | X server 基础设置 |
| `common/accounts-daemon.nix` | `desktop.base.nixos` | accounts-daemon |
| `common/appearance.nix` | `desktop.user.homeManager` | Xresources DPI、XDG 偏好、GTK |
| `common/cursor.nix` | `desktop.user.homeManager` | Home Manager 光标主题 |
| `common/xdg.nix` | `desktop.user.homeManager` | XDG user dirs、MIME、portal |
| `common/user.nix` | `desktop.user.homeManager` | 用户头像 |
| `common/mpris.nix` | `desktop.user.homeManager` | MPRIS proxy |
| `common/default-apps.nix` | `desktop-default-apps.homeManager` | MIME 默认应用 |
| `common/keyring.nix` | `desktop.provides.keyring`、会话 includes、preservation | GNOME Keyring |
| `common/nautilus.nix` | `desktop.nautilus.nixos`、会话 includes | Nautilus 与文件预览相关服务 |
| `common/boot-label.nix` | 各会话的 `.nixos` | 启动标签 |
 
### components/desktop-shell/noctalia

以下文件均向 `desktop-shell.provides.noctalia.homeManager` 写入配置：

- `config.nix`：Noctalia 启用、基础设置及 preservation 规则
- `bar.nix`、`shell.nix`、`osd.nix`、`idle.nix`、`opacity.nix`、`wallpaper.nix`：界面及行为配置
- `themes.nix`：Noctalia 与其他应用的主题联动
- `hook.nix`：启动、锁屏/解锁、主题变化钩子

桌面环境差异由独立文件叠加：
- `desktop/hyprland.nix` → `desktop.sessions.hyprland.homeManager`
- `desktop/niri.nix` → `desktop.sessions.niri.homeManager`
- `desktop/umbriel.nix` → `desktop.sessions.umbriel.homeManager`

这三份是对会话 Aspect 的补充配置，不是 Noctalia provider 的反向依赖。

### components/launcher

- `launcher/default.nix` 定义 `launchers` 聚合 Aspect，按 `launchers` 参数映射到 `den.aspects.launcher._.${launcher}`。
- `launcher/vicinae/config.nix` 与 `extensions/*.nix` 向 `launcher.provides.vicinae.homeManager` 提供基础配置和扩展。
- `launcher/vicinae/desktop/*.nix` 分别向 Hyprland、Niri、Umbriel 会话写入快捷键/窗口规则。

### sessions

| 会话 | NixOS 文件 | Home Manager 文件 | 主要显式组合 |
|---|---|---|---|
| Hyprland | `sessions/hyprland/nixos.nix` | `sessions/hyprland/home-manager.nix` | Noctalia + 默认应用；另有 Nautilus、Keyring includes |
| Niri | `sessions/niri/nixos.nix` | `sessions/niri/home-manager.nix` | Noctalia + 默认应用；另有 Nautilus、Keyring includes |
| Umbriel | `sessions/umbriel/nixos.nix` | `sessions/umbriel/home-manager.nix` | Noctalia |
| KDE | `sessions/kde/nixos.nix` | `sessions/kde/home-manager.nix` | 默认应用 |
| COSMIC | `sessions/cosmic/nixos.nix` | `sessions/cosmic/home-manager.nix` | 未见本目录内的显式 includes |

会话内部的 `config/*.nix`（Niri、Umbriel、COSMIC）直接向相应的 `desktop-<session>.homeManager` 写配置；它们由 import-tree 装载，不需要再在会话文件中逐个 `imports`。

## 4. 外部模块依赖

| 位置 | 外部输入 | 用途 |
|---|---|---|
| `flatpak.nix` | `inputs.nix-flatpak.homeManagerModules.nix-flatpak` | Flatpak Home Manager 模块 |
| `sessions/cosmic/home-manager.nix` | `inputs.cosmic-manager.homeManagerModules.cosmic-manager` | COSMIC Home Manager 集成 |
| `sessions/kde/home-manager.nix` | `inputs.plasma-manager.homeModules.plasma-manager` | Plasma 配置模块 |
| `sessions/hyprland/nixos.nix` | `inputs.hyprland.packages.*` | Hyprland 与 portal 包 |
| `sessions/hyprland/home-manager.nix` | `inputs.hyprcapture.packages.*` | Hyprland 插件 |
| `sessions/umbriel/home-manager.nix` | `inputs.luciole.homeModules.default` | Luciole 文件管理器模块 |
| `components/launcher/vicinae/config.nix` | `inputs.vicinae-extensions.packages.*` | Vicinae 扩展包集 |

## 5. 需要特别留意的引用边界

1. **动态 Aspect 选择不是普通静态边**：`display-managers.default.nix` 根据 `dm` 选择 `display-managers._.${dm}`；`components/launcher/default.nix` 根据 `launchers` 选择 `launcher._.${launcher}`。若生成静态图，应标为动态边，不能假设所有 provider 都会启用。
2. **Provider 与消费者分离**：Noctalia、Vicinae 的公共配置放在 `provides.*` 下；会话文件通过 `includes` 消费它们。桌面环境覆盖文件则直接修改会话 Aspect。
3. **Preservation 是横切贡献**：Flatpak、Noctalia、Vicinae、Keyring、Greeter 分别向 `preservation.nixos` 写入条件目录规则，不应把它误画成会话之间的依赖。
4. **平台模块导入与 Aspect includes 不同**：COSMIC、Plasma Manager、Nix Flatpak、Luciole 等 `imports` 是外部 NixOS/Home Manager 模块；它们不构成 Den Aspect 的 `includes` 边。
5. **配置引用不等于模块引用**：例如 Noctalia theme 配置读取多个 `config.programs.*.enable`，属于选项/配置数据依赖，不应混入 Aspect 组合图。

## 6. 引用关系总览（精简）

```mermaid
flowchart LR
  subgraph Provider["组件 Provider"]
    NOCT["desktop-shell.provides.noctalia"]
    VICI["launcher.provides.vicinae"]
    DAPP["desktop-default-apps"]
    KEY["desktop.provides.keyring"]
    NAU["desktop.nautilus"]
  end
  subgraph Consumer["会话消费者"]
    H["desktop.sessions.hyprland"]
    N["desktop.sessions.niri"]
    U["desktop.sessions.umbriel"]
    K["desktop.sessions.kde"]
    C["desktop.sessions.cosmic"]
  end
  NOCT --> H
  NOCT --> N
  NOCT --> U
  DAPP --> H
  DAPP --> N
  DAPP --> K
  KEY --> H
  KEY --> N
  NAU --> H
  NAU --> N
  VICI -. "launchers 参数选择" .-> H
  VICI -. "launchers 参数选择" .-> N
  VICI -. "launchers 参数选择" .-> U
```

> 虚线的 Vicinae 会话关联表示仓库中存在会话专属配置文件；是否装载公共 Vicinae provider 仍由 Host 的 `launchers` 选择决定，不能仅凭文件存在断言它已启用。


## Profiles 与 Host 组合

Profiles 已拆分为独立场景角色，具体定义见 [Profiles README](../profiles/README.md)。

- `profiles.desktop.base`：桌面基础能力，不隐式安装整套桌面应用。
- `profiles.desktop.apps.*`：按浏览器、通信、办公、笔记、媒体、音频、游戏、远程、邮件、API 客户端、数据库和 Flatpak 分类的可选应用角色。
- `profiles.desktop.sessions.*`：只负责对应桌面会话及会话专属组件，不再隐式包含 workstation。
- `profiles.workstation.*`：CLI、编辑器、终端、开发语言和远程工作工具等工作站角色。
- Host 显式组合桌面基础、桌面会话、应用类别和工作站角色。

`_.` 仍是角色聚合器访问私有功能的命名空间；它不是面向 Host 的公共功能入口。
