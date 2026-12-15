<div align="center">

<img src="docs/assets/brand.svg" width="112" height="112" alt="RCGUI 标志：云端存储与原生桌面窗口" />

# RCGUI

### 原生、轻量的跨平台 rclone 桌面客户端（Windows & Linux）

**Native, Lightweight Desktop Frontend for [rclone](https://rclone.org/) on Windows & Linux (Rust + Slint · No WebView)**

[![Release](https://img.shields.io/github/v/release/h897105167/rclone_gui_windows?style=flat-square&logo=github&color=2563EB)](https://github.com/h897105167/rclone_gui_windows/releases)
[![CI](https://img.shields.io/github/actions/workflow/status/h897105167/rclone_gui_windows/ci.yml?branch=main&style=flat-square&logo=githubactions&label=CI)](https://github.com/h897105167/rclone_gui_windows/actions/workflows/ci.yml)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%2F11%20%7C%20Linux%20(x64)-0078D4?style=flat-square&logo=linux&logoColor=white)](https://github.com/h897105167/rclone_gui_windows/releases)
[![Tech Stack](https://img.shields.io/badge/Stack-Rust%20%2B%20Slint-DEA584?style=flat-square&logo=rust&logoColor=white)](https://slint.dev)
[![Language](https://img.shields.io/badge/Language-zh--CN%20%7C%20en-8B5CF6?style=flat-square)](#features)
[![Downloads](https://img.shields.io/github/downloads/h897105167/rclone_gui_windows/total?style=flat-square&logo=github)](https://github.com/h897105167/rclone_gui_windows/releases)
[![Plugin Store](https://img.shields.io/badge/Plugin%20Store-GitHub%20Pages-0EA5E9?style=flat-square&logo=githubpages&logoColor=white)](https://h897105167.github.io/rclone_gui_windows/store/)

<br/>

**[简体中文](README.md)** • **[English](README_EN.md)**

<br/>

[🌟 功能概览](#highlights) • [✨ 核心特性](#features) • [⚙️ 内核与架构](#architecture) • [🧩 插件与商店](#plugins) • [🚀 下载与安装](#download) • [🛠️ 本地与云端构建](#build)

[💻 命令行与安全](#cli) • [📚 文档索引](#docs) • [🤝 参与贡献](#contributing) • [⭐ Star 历史](#star-history) • [📋 更新日志](docs/CHANGELOG.md)

</div>

---

<a id="intro"></a>

## 📖 简介

**RCGUI** 是一款专为 Windows 10 / 11 打造的原生 [rclone](https://rclone.org/) 桌面前端，使用 **Rust + [Slint](https://slint.dev)** 构建。不内嵌 WebView 浏览器内核，所有窗口与控件由 Slint 原生绘制，通过 rclone 自身的 RC API 完成连接、传输、挂载与服务管理。

> [!NOTE]
> **版本发布以 [GitHub Releases](https://github.com/h897105167/rclone_gui_windows/releases) 为准**（当前代码树版本 **0.4.0**，新增 Linux x64 便携包与 `.deb` 安装包；完整版本历史与措辞规则见 [`docs/CHANGELOG.md`](docs/CHANGELOG.md) 与 [`docs/VERSIONING.md`](docs/VERSIONING.md)）。`v0.3.4` 仅保留 tag、未发布 Release 产物。

> 💡 **设计重点**：
> - **原生界面，无 WebView**：纯 Rust + Slint 渲染，支持深浅主题、4 套强调色与托盘/任务栏图标实时联动；
> - **开箱即用且边界清晰**：默认由 RCGUI 启动并托管自带的 `rclone.exe`（受管内核），同时将连接外部 `rclone rcd` 保留为一等公民；
> - **严格进程安全**：仅通过 PID + Windows Job Object 停止自己拉起的子进程，绝不调用 `core/quit`，绝不误杀外部 `rclone.exe`；
> - **WASI 插件沙箱**：插件运行在 `wasm32-wasip1` 沙箱中，按最小权限声明能力，安装与解压前后均强制校验 SHA-256。

---

<a id="highlights"></a>

## 🌟 功能概览

| 功能模块 | 核心能力 |
| :--- | :--- |
| **仪表盘（Dashboard）** | 实时展示连接状态、当前端点，汇总远程 / 挂载 / 服务 / 传输计数与近期操作记录 |
| **双栏文件浏览（Files）** | 本地磁盘与远程云盘双栏视图，支持排序、多选、上传文件与文件夹、拖拽互传 |
| **资源管理器集成** | 可选零提权注册 HKCU 右键菜单「上传到远程（RCGUI）」，支持文件与文件夹混合多选整批上传 |
| **远程管理（Remotes）** | 新建、编辑、删除 rclone 远程配置，列表自动读取当前内核原生后端与已启用插件预设 |
| **磁盘挂载（Mounts）** | 配合 WinFsp 将远程云盘挂载为 Windows 本地盘符，支持常用缓存模式与启停管理 |
| **文件服务（Serve）** | 一键启动 WebDAV / HTTP / FTP / SFTP 共享服务，查看监听地址并随时停止 |
| **传输与同步（Transfers / Sync）** | 实时监控活跃任务进度、速度与历史日志，支持目录同步与备份任务 |
| **受管内核 & 外部端点** | 默认托管自带增强版 rclone 内核（支持固定 RC 端口），也可无缝切换连接已有外部 RC 端点 |
| **插件体系 & 插件商店** | WASI 沙箱插件支持声明式面板、随软件启停与定时动作；内置插件商店一键校验安装 |
| **外观与多语言** | 跟随系统 / 浅色 / 深色主题，蓝 / 绿 / 紫 / 橙 4 套强调色，简体中文与 English 即时切换 |
| **诊断与 CLI** | 支持一键导出脱敏日志，并提供 `--diagnostics --json`、`--validate-config`、`--upload` 等命令行入口 |

> 📋 完整变更记录与历史版本说明请查看 [`docs/CHANGELOG.md`](docs/CHANGELOG.md)。

---

<a id="features"></a>

## ✨ 核心特性

### 1. ⚡ 双模式内核：开箱即用，也尊重你现有的 rclone

从 0.3.x 起，RCGUI 默认采用**受管内核（Managed Core）**——点开图标即可直接使用，同时完整保留连接外部 `rclone rcd` 的工作方式：

<div align="center">
  <img src="docs/assets/core-modes.svg" alt="两种内核模式：受管内核（默认）与外部端点" width="720" />
</div>

| 模式 | 谁启动 rclone | 谁可以停止它 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **受管内核（默认）** | RCGUI 在回环地址上以内存随机密码启动随包 `rclone.exe`（支持设置固定 RC 端口） | 仅 RCGUI，且**只能**停它自己启动的那个进程 | 双击即用，不想折腾命令行与服务管理 |
| **外部端点** | 你自己手动启动或交由系统服务管理 | 仅你自己，RCGUI 退出或切换时只断开连接 | 机器上已有 `rclone rcd` 服务，需要单一事实来源 |

**三条不可突破的安全红线**（详见 [`AGENTS.md`](AGENTS.md) 与 [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)）：
- RCGUI 只停止**自己启动**的子进程（PID + Job Object 双重绑定），永不调用 `core/quit`，永不扫描或结束机器上的其他 `rclone.exe`；
- 内核启动失败（包括固定端口被占用）时明确报错并保持停止，绝不后台无限重试，也不静默更换端口；
- 受管内核凭据每次启动现生成，仅存于内存中，永不落盘或写入日志。

---

### 2. 📂 双栏文件管理 & Windows 右键上传

- **左右双栏联动**：左侧本地磁盘、右侧远程存储，支持排序、多选、跨栏拖拽上传/下载，以及直接**上传整个文件夹**（保留顶层目录名与 S3 空目录处理）；
- **资源管理器右键集成**：在「设置 → 常规 → 资源管理器集成」中一键注册或移除右键菜单「上传到远程（RCGUI）」；仅写当前用户注册表 `HKCU`（无需管理员提权），支持文件与文件夹混合多选并通过单实例 IPC 汇聚到主窗口。

---

### 3. 🎨 原生视觉体验与强调色联动

- **统一视觉标识**：exe、任务栏、系统托盘、安装向导、标题栏与品牌图共用同一套「云窗界面」设计，纯 Rust 4×4 超采样抗锯齿渲染，从 16px 托盘到高分屏大图标均边缘清晰；
- **动态主题配色**：支持浅色 / 深色 / 跟随系统，提供**蓝 / 绿 / 紫 / 橙** 4 套强调色，切换后窗口控件、标题栏标志与系统托盘图标实时同步变色。

---

<a id="plugins"></a>

## 🧩 WASI 插件体系与插件商店

RCGUI 通过内嵌的 `wasm32-wasip1` 沙箱支持独立插件扩展，插件可声明自己的交互面板、权限清单（`kv` / `ui` / `fs` / `http` / `proc` / `net` / `rclone` / `env`）以及随软件启停钩子；所有插件包在拉取与解压前都会强制校验 SHA-256。

- **在线插件商店页**：[https://h897105167.github.io/rclone_gui_windows/store/](https://h897105167.github.io/rclone_gui_windows/store/)
- **当前收录插件**：

| 插件 | 简介 | 分发方式 | 仓库 |
| :--- | :--- | :--- | :--- |
| **图床 (`imagehost`)** | 将图片上传到自有 rclone 远程并获取直链 / 短链 | 随包附带 & 商店 | [rcgui-plugin-imagehost](https://github.com/h897105167/rcgui-plugin-imagehost) |
| **Teldrive (`teldrive`)** | 一键部署与升级 Teldrive、登录 Telegram、配置并挂载远程，支持随软件启停 | 随包附带 & 商店 | [rcgui-plugin-teldrive](https://github.com/h897105167/rcgui-plugin-teldrive) |
| **K-Vault (`kvault`)** | K-Vault 站点连接向导、WebDAV 预设与目录文件管理 | 插件商店按需安装 | [rcgui-plugin-kvault](https://github.com/h897105167/rcgui-plugin-kvault) |

<details open>
<summary><b>🖼️ 插件界面与商店预览</b></summary>
<br/>
<div align="center">
  <img src="docs/plugins-store-preview.png" alt="RCGUI 插件窗口商店标签页预览" width="720" />
  <p><sub>插件窗口「商店」标签页布局预览（图中部分条目为测试示例数据，实际收录内容以商店索引为准）</sub></p>
  <br/>
  <img src="docs/oneclick-plugin-panel.png" alt="RCGUI 插件声明式配置面板示例" width="720" />
  <p><sub>WASI 插件声明式操作面板示例</sub></p>
</div>
</details>

> 📖 想开发或提交插件？请阅读 [`docs/PLUGIN.md`](docs/PLUGIN.md) 与 [`docs/store/README.md`](docs/store/README.md)。

---

<a id="architecture"></a>

## ⚙️ 系统架构

<div align="center">
  <img src="docs/assets/architecture.svg" alt="RCGUI 五层架构图：界面外壳、内核管理、RC 传输、插件沙箱、服务层" width="760" />
</div>

五层解耦设计，只有第一层触碰屏幕：

| 层级 | 核心职责 |
| :--- | :--- |
| **Shell / UI** | Slint 原生视图、键盘导航与插件声明式面板渲染；耗时操作全部下沉至异步任务 |
| **Core Manager** | 受管内核与外部端点切换、`rclone.exe` 发现、子进程健康监控与有序退出 |
| **RC Transport** | rclone RC API 的强类型客户端：握手、超时、错误映射与远端状态投影 |
| **Plugin Sandbox** | `wasm32-wasip1` WASI 宿主、能力权限代理、插件独立存储与 HTTP 入口分发 |
| **Services** | 更新检查、插件商店、配置备份、同步任务、日志脱敏导出与 CLI 诊断 |

<details>
<summary><b>📁 查看项目目录结构</b></summary>

```text
crates/
  app/       Slint 视图、RC 接线、内嵌 HTTP 服务、受管内核（core.rs）、
             图标渲染（icon_asset.rs）、服务模块（store / update / backup / sync / cli）
  i18n/      中英文词典与 t / f 本地化辅助函数
  profile/   带版本控制的 rcgui.conf 配置导入导出格式
  rc/        rclone RC API 强类型客户端
  rclone/    进程附着与可执行文件发现（守卫测试断言其不创建子进程）
  plugin/    WASI 插件宿主、能力代理与包清单校验
plugins/
  manifest.json   随包插件的 tag、资产名与 SHA-256 锁清单
packaging/        内核锁清单（core-manifest.json）与 Inno Setup 安装脚本
scripts/          本地构建、拉取插件/内核、发布打包与性能测量脚本
docs/             架构文档、插件协议、商店静态页与索引、版本与发布规范
```

</details>

---

<a id="download"></a>

## 🚀 下载与安装

前往 **[GitHub Releases](https://github.com/h897105167/rclone_gui_windows/releases)** 获取最新 Windows / Linux x64 发布包：

| 发行包 | 文件名格式 | 特点与数据目录 |
| :--- | :--- | :--- |
| **Windows 安装版（Setup）** | `RCGUI-<version>-windows-x64-setup.exe` | 默认按当前用户安装至 `%LOCALAPPDATA%\Programs\RCGUI`（无需管理员权限）；数据位于 `%APPDATA%\RCGUI`，升级与卸载均保留用户数据 |
| **Windows 便携版（Portable）** | `RCGUI-<version>-windows-x64-portable.zip` | 解压即用；在 `rclone-gui.exe` 同级放置空文件 `portable` 即可将数据写入旁边的 `data\` 目录 |
| **Linux 安装包（.deb）** | `RCGUI-<version>-linux-x64.deb` | Debian / Ubuntu 系执行 `sudo apt install ./RCGUI-<version>-linux-x64.deb` 安装，自动注册桌面菜单与图标；数据位于 `~/.config/rcgui` |
| **Linux 便携版（.tar.gz）** | `RCGUI-<version>-linux-x64-portable.tar.gz` | 解压即用，支持 X11 与 Wayland（无需 GTK/WebView）；内置 `install-desktop.sh` 可一键安装当前用户桌面快捷方式 |
| **哈希校验文件** | `SHA256SUMS` | 记录当次发布全部 Windows / Linux 产物的 SHA-256，运行前可使用 `sha256sum -c` 或 PowerShell `Get-FileHash` 核对 |

> [!TIP]
> **关于随包 rclone 内核与挂载依赖**：
> - 发布包默认内置增强版内核 **[gulp79/rclone-extra](https://github.com/gulp79/rclone-extra)**（`v1.76.0-extra`，在官方 rclone v1.76.0 基础上额外包含 `alist` / `alldebrid` / `teldrive` / `terabox` 等后端），来源与校验和记录在包内 `core/.fetched.json`，第三方许可证齐备于 `licenses/` 目录；
> - 如需本地磁盘挂载功能：Windows 请安装 [WinFsp](https://winfsp.dev/)，Linux 请安装 `fuse3`（如 `sudo apt install fuse3`）；仅做文件传输、远程管理或 Serve 服务时无需安装。

<details>
<summary><b>🔄 从 0.2.x 升级注意事项</b></summary>

- 数据目录保持为 `%APPDATA%\RCGUI`；首次启动会自动迁移旧版 `%APPDATA%\rclone-gui\` 配置，既有设置不会丢失；
- 若之前通过「一键插件」部署过 `bin\rclone.exe`，文件仍在磁盘上。新版本默认使用自带受管内核，如需继续使用旧二进制，可在设置中指定自定义内核路径，或自行运行 `rclone rcd` 并切换为**外部端点**模式；
- 使用 **Teldrive** 远程时请确保所选内核包含 `teldrive` 后端（默认增强版内核与 Teldrive 插件部署的内核均已包含）。

</details>

---

<a id="build"></a>

## 🛠️ 本地与云端构建

### 云端构建（无需本地安装 Rust）

仓库的 `.github/workflows/ci.yml` 会在每次 Push、Pull Request 以及每日定时任务中自动完成格式检查（`rustfmt`）、Windows 全量单元测试、跨仓库真实 WASM 插件集成测试与便携包冒烟验证。

无需本地工具链也可直接在 GitHub Actions 手动触发 **`release`** 工作流（`Actions` → `release` → `Run workflow`），产出完整的安装版、便携版与 `SHA256SUMS` 供测试下载（不会自动创建 Release，仅推送 `v*` tag 时发版）。

### 本地从源码构建

**Windows**（x64、Rust MSVC 工具链、`rustup target add wasm32-wasip1`）：

```powershell
git clone https://github.com/h897105167/rclone_gui_windows.git
cd rclone_gui_windows

# 自动拉取校验锁清单中的插件与 rclone 内核并编译 Release 版本
.\scripts\build.ps1 -Release
```

**Linux**（x64、Rust 工具链、基础窗口与字体开发头 `libxkbcommon-dev libfontconfig1-dev libwayland-dev libx11-dev libxcursor-dev libxi-dev libxrandr-dev pkg-config`）：

```bash
git clone https://github.com/h897105167/rclone_gui_windows.git
cd rclone_gui_windows

# 自动拉取校验插件与 Linux rclone 内核，编译并产出 .tar.gz 与 .deb
bash ./scripts/build-linux.sh
```

常用参数：`-SkipPlugins`（跳过拉取插件）、`-SkipCore`（不内置内核）、`-CoreSource upstream`（改用官方原版 rclone）、`-CoreZip <路径>`（使用本地内核压缩包）、`-Run`（编译后直接启动）。

打包发布件：`.\scripts\build-release.ps1`；性能测量：`.\scripts\measure-perf.ps1 -Exe .\target\release\rclone-gui.exe -Samples 5 -Json`（指标口径见 [`docs/PERFORMANCE.md`](docs/PERFORMANCE.md)）。

---

<a id="cli"></a>

## 💻 命令行与安全

RCGUI 提供面向排查与脚本集成的命令行子接口（完整契约见 [`docs/CLI.md`](docs/CLI.md)）：

```powershell
rclone-gui.exe --version
rclone-gui.exe --diagnostics --json
rclone-gui.exe --validate-config <path>
rclone-gui.exe --list-plugins
rclone-gui.exe --upload -- <本地文件或文件夹路径...>
```

**安全与隐私约束**：
- **最小进程权限**：受管内核仅追踪并停止 RCGUI 自身创建的进程树；外部端点模式下仅断开连接；
- **双重哈希校验**：插件包在下载和解压到 `%APPDATA%\RCGUI\plugins\<id>\` 前各做一次 SHA-256 校验，不匹配即硬失败；
- **日志导出自动脱敏**：设置页导出的诊断日志会自动将密码、Token、Cookie、URL 查询串与 `user:password@` 口令替换为 `***`；
- **洁净构建产物**：打包与 CI 严禁携带本地凭据、Token 或开发机绝对路径。

---

<a id="docs"></a>

## 📚 文档索引

| 文档 | 内容说明 |
| :--- | :--- |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | 五层架构、内核模式、并发模型、缓存、凭据与状态清单 |
| [`docs/PLUGIN.md`](docs/PLUGIN.md) | WASI 插件清单、权限能力、动作协议与 HTTP 入口 |
| [`docs/store/README.md`](docs/store/README.md) | 插件商店索引 schema、提交规范与审核流程 |
| [`docs/CLI.md`](docs/CLI.md) | 命令行参数契约与可访问性树导出说明 |
| [`docs/RELEASE.md`](docs/RELEASE.md) | 产物命名、校验清单、内核锁文件与发布流程 |
| [`docs/VERSIONING.md`](docs/VERSIONING.md) | 版本规则、Tag 策略与变更记录写法 |
| [`docs/CHANGELOG.md`](docs/CHANGELOG.md) | 完整变更日志（最新在上） |
| [`docs/PERFORMANCE.md`](docs/PERFORMANCE.md) | 性能采集方法与客观引用口径 |
| [`docs/proxy-verification.md`](docs/proxy-verification.md) | 各 rclone 后端代理支持情况实测记录 |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | 参与贡献指南、审查门槛与构建约定 |

---

<a id="contributing"></a>

## 🤝 参与贡献

欢迎通过 [Issues](https://github.com/h897105167/rclone_gui_windows/issues) 反馈问题、提出建议或提交插件，也欢迎直接发起 [Pull Request](https://github.com/h897105167/rclone_gui_windows/pulls)。改动前请先阅读 [`CONTRIBUTING.md`](CONTRIBUTING.md) 与 [`AGENTS.md`](AGENTS.md)，确保遵循进程安全边界与版本措辞规范。

### 🙏 贡献者

<a href="https://github.com/h897105167/rclone_gui_windows/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=h897105167/rclone_gui_windows" alt="RCGUI GitHub 贡献者列表" />
</a>

---

<a id="star-history"></a>

## ⭐ Star 历史 (Star History)

<a href="https://www.star-history.com/#h897105167/rclone_gui_windows&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=h897105167/rclone_gui_windows&amp;type=Date&amp;theme=dark" />
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=h897105167/rclone_gui_windows&amp;type=Date" />
    <img alt="RCGUI Star History" src="https://api.star-history.com/svg?repos=h897105167/rclone_gui_windows&amp;type=Date" width="100%" />
  </picture>
</a>

---

## 📄 许可证

本仓库尚未声明项目开源许可证，因此除 GitHub 服务条款与适用法律允许的范围外，暂不授予额外复用许可。随包分发的第三方组件保留其各自许可证，全部收录在发布包的 `licenses/` 目录中（例如 rclone 采用 MIT 许可证）。
