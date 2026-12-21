<div align="center">

<img src="docs/assets/brand.svg" width="112" height="112" alt="RCGUI Brand Icon: Cloud and Native Desktop Window" />

# RCGUI

### Native, Lightweight Cross-Platform Desktop Frontend for [rclone](https://rclone.org/)

**Windows & Linux (x64 / ARM64) · Rust + [Slint](https://slint.dev) · No WebView · Managed Core & WASI Plugins**

[![Release](https://img.shields.io/github/v/release/h897105167/rclone-GUI?style=flat-square&logo=github&color=2563EB)](https://github.com/h897105167/rclone-GUI/releases)
[![CI](https://img.shields.io/github/actions/workflow/status/h897105167/rclone-GUI/ci.yml?branch=main&style=flat-square&logo=githubactions&label=CI)](https://github.com/h897105167/rclone-GUI/actions/workflows/ci.yml)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux%20(x64%20%2F%20ARM64)-0078D4?style=flat-square&logo=linux&logoColor=white)](https://github.com/h897105167/rclone-GUI/releases)
[![Tech Stack](https://img.shields.io/badge/Stack-Rust%20%2B%20Slint-DEA584?style=flat-square&logo=rust&logoColor=white)](https://slint.dev)
[![Language](https://img.shields.io/badge/Language-zh--CN%20%7C%20en-8B5CF6?style=flat-square)](#features)
[![Downloads](https://img.shields.io/github/downloads/h897105167/rclone-GUI/total?style=flat-square&logo=github)](https://github.com/h897105167/rclone-GUI/releases)
[![Plugin Store](https://img.shields.io/badge/Plugin%20Store-GitHub%20Pages-0EA5E9?style=flat-square&logo=githubpages&logoColor=white)](https://h897105167.github.io/rclone-GUI/store/)

<br/>

**[简体中文](README.md)** • **[English](README_EN.md)**

<br/>

[🌟 Overview](#highlights) • [✨ Features](#features) • [⚙️ Architecture](#architecture) • [🧩 Plugins & Store](#plugins) • [🚀 Download](#download) • [🛠️ Build](#build)

[💻 CLI & Security](#cli) • [📚 Docs](#docs) • [🤝 Contributing](#contributing) • [⭐ Star History](#star-history) • [📋 Changelog](docs/CHANGELOG.md)

</div>

---

<a id="intro"></a>

## 📖 Introduction

**RCGUI** is a native Windows 10 / 11 desktop front end for [rclone](https://rclone.org/), built with **Rust** and **[Slint](https://slint.dev)**. There is no embedded browser or WebView: the UI is rendered natively and communicates with rclone over rclone's own RC API.

> [!NOTE]
> **Published builds live on [GitHub Releases](https://github.com/h897105167/rclone-GUI/releases)** (current tree version: **0.4.3**, supporting Windows & Linux on **x64 / ARM64**; full history and release rules are documented in [`docs/CHANGELOG.md`](docs/CHANGELOG.md) and [`docs/VERSIONING.md`](docs/VERSIONING.md)). `v0.3.4` has a tag without a Release and is not a shipped build.

> 💡 **Design Highlights**:
> - **Native UI, Zero WebView**: Rust + Slint rendering with light/dark themes, 4 accent colors, and unified anti-aliased app/tray/titlebar iconography;
> - **Out-of-the-Box Managed Core**: Owns a bundled local `rclone.exe` by default while keeping external `rclone rcd` endpoints as a first-class option;
> - **Strict Process Boundaries**: Stops only the exact child process it started (PID + Windows Job Object); never calls `core/quit` and never kills foreign `rclone.exe` processes;
> - **WASI Plugin Sandbox**: Runs `wasm32-wasip1` plugins with explicit capability grants and mandatory SHA-256 verification before install and unpack.

---

<a id="highlights"></a>

## 🌟 Overview

| Area | Capabilities |
| :--- | :--- |
| **Dashboard** | Live connection status, active endpoint, counters for remotes / mounts / services / transfers, and recent activity |
| **Two-Pane File Browser** | Local disk on the left, remote storage on the right; sorting, multi-select, drag-and-drop, and folder upload |
| **Explorer Integration** | Optional per-user HKCU context menu ("Upload to Remote (RCGUI)") with mixed file & folder multi-select |
| **Remotes** | Create, edit, and delete rclone remotes backed by the active core's native backends and enabled plugin presets |
| **Mounts** | Mount remotes as Windows drive letters via WinFsp with configurable cache modes and lifecycle controls |
| **Serve** | Launch WebDAV / HTTP / FTP / SFTP servers on any remote with live address display and one-click stop |
| **Transfers & Sync** | Real-time transfer speed/progress monitor plus sync and backup task management |
| **Managed Core / External RC** | Bundled enhanced rclone core with optional fixed RC port, or seamless attach to an existing `rclone rcd` |
| **Plugins & Store** | WASI sandboxed plugins with declarative UI panels, follow-app lifecycle hooks, and verified store installs |
| **Themes & i18n** | System / Light / Dark modes, Blue / Green / Purple / Orange accents, and instant Chinese / English switching |
| **CLI & Diagnostics** | One-click redacted log export plus `--diagnostics --json`, `--validate-config`, and `--upload` CLI commands |

---

<a id="features"></a>

## ✨ Features

### 1. ⚡ Dual Core Modes: Managed by Default, External When You Want

<div align="center">
  <img src="docs/assets/core-modes.svg" alt="Two core modes: managed core (default) and external endpoint" width="720" />
</div>

| Mode | Who starts rclone | Who may stop it | Best for |
| :--- | :--- | :--- | :--- |
| **Managed core (default)** | RCGUI launches the bundled `rclone.exe` on loopback with an in-memory random password (optional fixed RC port) | RCGUI, and **only** the exact process it started | Click the icon and start using rclone immediately |
| **External endpoint** | You (manually or via a service manager) | You; RCGUI only disconnects | Sharing an existing `rclone rcd` instance across tools |

Safety invariants (see [`AGENTS.md`](AGENTS.md) & [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)):
- RCGUI stops **only** its own child process via PID + Job Object — never `core/quit`, never process-name scanning;
- Startup failures (including fixed-port conflicts) report the exact error and stay stopped without silent port fallback;
- Managed-core credentials are generated per launch, kept in memory, and never written to logs.

### 2. 📂 Two-Pane File Browser & Explorer Context Menu

- Browse local folders and remote storage side by side with drag-and-drop, multi-select, and recursive folder uploads (preserving top-level directory names and S3 empty directories);
- Enable Windows Explorer integration under **Settings → General** (writes strictly to `HKCU`, no UAC elevation required) to right-click any selection of files/folders and send them directly to RCGUI.

### 3. 🎨 Unified Native Look & Dynamic Accent Icon

- Consistent "Cloud + Native Window" emblem across the `.ico` executable/installer resource, live taskbar & tray HICON, Slint titlebar `AppMark`, and README brand vector — rendered with pure-Rust 4×4 supersampled anti-aliasing;
- Automatically adapts to your chosen theme accent (Blue / Green / Purple / Orange).

---

<a id="plugins"></a>

## 🧩 WASI Plugins & Store

RCGUI hosts `wasm32-wasip1` plugins with explicit capability grants (`kv`, `ui`, `fs`, `http`, `proc`, `net`, `rclone`, `env`), declarative Slint panels, and mandatory SHA-256 verification.

- **Plugin Store Page**: [https://h897105167.github.io/rclone-GUI/store/](https://h897105167.github.io/rclone-GUI/store/)

| Plugin | Description | Distribution | Repository |
| :--- | :--- | :--- | :--- |
| **Image host (`imagehost`)** | Upload images to your rclone remote with direct / short links | Bundled & Store | [rcgui-plugin-imagehost](https://github.com/h897105167/rcgui-plugin-imagehost) |
| **Teldrive (`teldrive`)** | Deploy & update Teldrive, sign in to Telegram, configure & mount remotes, follow-app autostart/stop | Bundled & Store | [rcgui-plugin-teldrive](https://github.com/h897105167/rcgui-plugin-teldrive) |
| **K-Vault (`kvault`)** | K-Vault connection wizard, WebDAV preset, and remote file actions | Store install | [rcgui-plugin-kvault](https://github.com/h897105167/rcgui-plugin-kvault) |

<details open>
<summary><b>🖼️ Plugin Store & Panel Previews</b></summary>
<br/>
<div align="center">
  <img src="docs/plugins-store-preview.png" alt="RCGUI plugin store tab preview" width="720" />
  <p><sub>Plugin Store tab layout preview (contains QA sample rows; live listings come from <code>docs/store/index.json</code>)</sub></p>
  <br/>
  <img src="docs/oneclick-plugin-panel.png" alt="RCGUI declarative plugin panel example" width="720" />
  <p><sub>Declarative WASI plugin panel example</sub></p>
</div>
</details>

---

<a id="architecture"></a>

## ⚙️ Architecture

<div align="center">
  <img src="docs/assets/architecture.svg" alt="RCGUI five-layer architecture" width="760" />
</div>

| Layer | Responsibility |
| :--- | :--- |
| **Shell / UI** | Slint native views, keyboard navigation, and declarative plugin settings panels |
| **Core Manager** | Managed core vs. external endpoint selection, `rclone.exe` discovery, health checks, orderly shutdown |
| **RC Transport** | Typed rclone RC API client: handshake, timeouts, error mapping, state projection |
| **Plugin Sandbox** | `wasm32-wasip1` WASI host, capability broker, per-plugin KV/storage, HTTP entry dispatch |
| **Services** | Update check, plugin store, config backup, sync tasks, redacted log export, and CLI diagnostics |

<details>
<summary><b>📁 Project Layout</b></summary>

```text
crates/
  app/       Slint views, RC wiring, embedded HTTP server, managed core (core.rs),
             procedural SDF icon renderer (icon_asset.rs), and app services
  i18n/      Chinese/English dictionaries and t / f helpers
  profile/   Versioned rcgui.conf import/export format
  rc/        Typed client for rclone's RC API
  rclone/    Attach & exe discovery only (guard test asserts zero process spawning)
  plugin/    WASI plugin host, capability broker, and package manifest verification
plugins/
  manifest.json   Pinned plugin tags, asset names, and SHA-256 checksums
packaging/        Pinned core manifest and Inno Setup installer script
scripts/          Build, fetch, release packaging, and performance measurement scripts
docs/             Architecture, plugin spec, store static site, versioning, and release docs
```

</details>

---

<a id="download"></a>

## 🚀 Download & Install

Get the latest Windows & Linux x64 builds from **[GitHub Releases](https://github.com/h897105167/rclone-GUI/releases)**:

| Package | Filename | Notes |
| :--- | :--- | :--- |
| **Windows Installer** | `RCGUI-<version>-windows-x64-setup.exe` | Per-user install to `%LOCALAPPDATA%\Programs\RCGUI`; user data in `%APPDATA%\RCGUI` is preserved across upgrades/uninstalls |
| **Windows Portable** | `RCGUI-<version>-windows-x64-portable.zip` | Unzip and place an empty `portable` file beside `rclone-gui.exe` to store data in a local `data\` folder |
| **Linux Debian/Ubuntu (.deb)** | `RCGUI-<version>-linux-x64.deb` | Install via `sudo apt install ./RCGUI-<version>-linux-x64.deb`; stores user data in `~/.config/rcgui` |
| **Linux Portable (.tar.gz)** | `RCGUI-<version>-linux-x64-portable.tar.gz` | Extract and run on X11 or Wayland (no WebView/GTK required); includes `install-desktop.sh` |
| **Checksums** | `SHA256SUMS` | SHA-256 digests for every Windows & Linux release asset |

> [!TIP]
> Releases bundle the enhanced **[gulp79/rclone-extra](https://github.com/gulp79/rclone-extra)** (`v1.76.0-extra`) core by default (adding backends such as `alist`, `alldebrid`, `teldrive`, and `terabox`), with provenance recorded in `core/.fetched.json` and third-party licenses in `licenses/`. For mounts, install [WinFsp](https://winfsp.dev/) on Windows or `fuse3` on Linux.

---

<a id="build"></a>

## 🛠️ Build

### Cloud Build (GitHub Actions)

Every push, PR, and scheduled daily run executes `.github/workflows/ci.yml` (`cargo fmt`, Windows unit tests, cross-repo real WASM plugin integration, and portable smoke packaging). You can also manually trigger `.github/workflows/release.yml` (`Actions` → `release` → `Run workflow`) to build downloadable artifacts without publishing a Release.

### Local Build

Requirements: Windows 10/11 x64, Rust MSVC toolchain, and `rustup target add wasm32-wasip1`.

```powershell
git clone https://github.com/h897105167/rclone-GUI.git
cd rclone-GUI
.\scripts\build.ps1 -Release
```

Optional flags: `-SkipPlugins`, `-SkipCore`, `-CoreSource upstream`, `-CoreZip <path>`, `-Run`.
Release packaging: `.\scripts\build-release.ps1`. Performance sampling: `.\scripts\measure-perf.ps1 -Exe .\target\release\rclone-gui.exe -Samples 5 -Json` (methodology in [`docs/PERFORMANCE.md`](docs/PERFORMANCE.md)).

---

<a id="cli"></a>

## 💻 CLI & Security

```powershell
rclone-gui.exe --version
rclone-gui.exe --diagnostics --json
rclone-gui.exe --validate-config <path>
rclone-gui.exe --list-plugins
rclone-gui.exe --upload -- <paths...>
```

- Stops only RCGUI-spawned child processes; external endpoints are disconnect-only.
- Verifies plugin SHA-256 both on fetch and before unpacking into `%APPDATA%\RCGUI\plugins\<id>\`.
- Exported diagnostic logs automatically redact passwords, tokens, cookies, URL query strings, and `user:password@` credentials.

---

<a id="docs"></a>

## 📚 Documentation

| Document | Topic |
| :--- | :--- |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Layers, core modes, concurrency, caching, credentials, and implementation status |
| [`docs/PLUGIN.md`](docs/PLUGIN.md) | Plugin manifest, capabilities, action protocol, and HTTP entry points |
| [`docs/store/README.md`](docs/store/README.md) | Store index schema, submission rules, and review gates |
| [`docs/CLI.md`](docs/CLI.md) | CLI contract and accessibility tree export |
| [`docs/RELEASE.md`](docs/RELEASE.md) | Release artifacts, checksums, pinned core manifest, and release checklist |
| [`docs/VERSIONING.md`](docs/VERSIONING.md) | Semantic versioning, tag policy, and changelog rules |
| [`docs/CHANGELOG.md`](docs/CHANGELOG.md) | Full changelog (newest first) |
| [`docs/PERFORMANCE.md`](docs/PERFORMANCE.md) | Measurement methodology and reporting rules |
| [`docs/proxy-verification.md`](docs/proxy-verification.md) | Verified proxy behavior across rclone backends |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Contribution workflow and review criteria |

---

<a id="contributing"></a>

## 🤝 Contributing

Issues, plugin submissions, and Pull Requests are welcome. Please read [`CONTRIBUTING.md`](CONTRIBUTING.md) and [`AGENTS.md`](AGENTS.md) before opening a PR.

<a href="https://github.com/h897105167/rclone-GUI/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=h897105167/rclone-GUI" alt="RCGUI Contributors" />
</a>

---

<a id="star-history"></a>

## ⭐ Star History

<a href="https://www.star-history.com/#h897105167/rclone-GUI&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=h897105167/rclone-GUI&amp;type=Date&amp;theme=dark" />
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=h897105167/rclone-GUI&amp;type=Date" />
    <img alt="RCGUI Star History" src="https://api.star-history.com/svg?repos=h897105167/rclone-GUI&amp;type=Date" width="100%" />
  </picture>
</a>

---

## 📄 License

This repository's original source code is licensed under [MITNC-1.0](LICENSE) (MIT + NO CLAUDE, a source-available license and not OSI open source): MIT-style permissions for everyone except Anthropic, PBC, its affiliates, personnel acting on its behalf, and automated systems it operates. Third-party components retain their own licenses and are bundled in `licenses/` within release archives (for example, rclone is MIT-licensed); they are not affected by this repository's license.
