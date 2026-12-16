#!/usr/bin/env bash
set -euo pipefail

# RCGUI Linux 构建与打包脚本（自动识别 x64 / arm64，也可用 --arch 指定）
# 产出：
#   dist/RCGUI-<version>-linux-<arch>-portable.tar.gz
#   dist/RCGUI-<version>-linux-<arch>.deb
#   dist/SHA256SUMS-linux-<arch>

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

SOURCE_KEY="${RCGUI_CORE_SOURCE:-}"
ARCH=""
SKIP_BUILD=0
SKIP_PLUGINS=0
SKIP_DEB=0
PLUGINS_ONLY=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --source)
      SOURCE_KEY="$2"
      shift 2
      ;;
    --arch)
      ARCH="$2"
      shift 2
      ;;
    --skip-build)
      SKIP_BUILD=1
      shift
      ;;
    --skip-plugins)
      SKIP_PLUGINS=1
      shift
      ;;
    --skip-deb)
      SKIP_DEB=1
      shift
      ;;
    --plugins-only)
      PLUGINS_ONLY=1
      shift
      ;;
    *)
      echo "未知参数: $1" >&2
      exit 2
      ;;
  esac
done

if [[ -z "$ARCH" ]]; then
  case "$(uname -m)" in
    x86_64|amd64) ARCH="x64" ;;
    aarch64|arm64) ARCH="arm64" ;;
    *)
      echo "不支持的 Linux 架构: $(uname -m)（支持 x64 / arm64）" >&2
      exit 2
      ;;
  esac
fi

case "$ARCH" in
  x64)
    DEB_ARCH="amd64"
    CORE_MANIFEST="packaging/core-manifest-linux.json"
    ;;
  arm64)
    DEB_ARCH="arm64"
    CORE_MANIFEST="packaging/core-manifest-linux-arm64.json"
    ;;
  *)
    echo "未知 --arch: $ARCH（仅支持 x64 / arm64）" >&2
    exit 2
    ;;
esac

VERSION="$(python3 - <<'PY'
import re
toml = open("Cargo.toml", encoding="utf-8").read()
m = re.search(r'(?ms)^\[workspace\.package\](.*?)(?=^\[|\Z)', toml)
assert m, "Cargo.toml 缺少 [workspace.package]"
vm = re.search(r'(?m)^\s*version\s*=\s*"([^"]+)"', m.group(1))
assert vm, "Cargo.toml 缺少 version"
print(vm.group(1))
PY
)"
echo "=== RCGUI Linux ${ARCH} 构建（版本 $VERSION） ==="

# 1. 拉取并校验随包 WASI 插件
if [[ "$SKIP_PLUGINS" -eq 0 ]]; then
  echo ">>> 拉取并校验随包插件（plugins/manifest.json）"
  python3 - <<'PY'
import hashlib, json, os, shutil, tempfile, urllib.request, zipfile

manifest = json.load(open("plugins/manifest.json", encoding="utf-8"))
assets_root = os.path.join("crates", "app", "assets", "plugins")
os.makedirs(assets_root, exist_ok=True)
excluded = {"onerclone"}

for p in manifest["plugins"]:
    pid = p["id"]
    pdir = p.get("dir") or pid
    if pid in excluded or pdir in excluded:
        continue
    dest = os.path.join(assets_root, pdir)
    marker = os.path.join(dest, ".fetched.json")
    want_sha = p["sha256"].lower()
    if os.path.exists(marker):
        try:
            cur = json.load(open(marker, encoding="utf-8"))
            if cur.get("sha256", "").lower() == want_sha and os.path.exists(os.path.join(dest, "main.wasm")):
                print(f"  [cache] {pid} {p['tag']} ({want_sha[:12]})")
                continue
        except Exception:
            pass
    url = f"{p['repo'].rstrip('/')}/releases/download/{p['tag']}/{p['asset']}"
    print(f"  [fetch] {pid} {p['tag']} <- {url}")
    with tempfile.TemporaryDirectory() as td:
        zpath = os.path.join(td, p["asset"])
        req = urllib.request.Request(url, headers={"User-Agent": "RCGUI-Linux-Build"})
        with urllib.request.urlopen(req, timeout=120) as resp, open(zpath, "wb") as out:
            shutil.copyfileobj(resp, out)
        got = hashlib.sha256(open(zpath, "rb").read()).hexdigest().lower()
        if got != want_sha:
            raise SystemExit(f"插件 {pid} sha256 不匹配：期望 {want_sha}，实际 {got}")
        if os.path.exists(dest):
            shutil.rmtree(dest)
        os.makedirs(dest, exist_ok=True)
        with zipfile.ZipFile(zpath) as zf:
            for member in zf.infolist():
                if member.is_dir():
                    continue
                name = member.filename.replace("\\", "/").lstrip("/")
                parts = [x for x in name.split("/") if x and x != "."]
                if ".." in parts:
                    raise SystemExit(f"插件包包含非法路径: {member.filename}")
                if len(parts) > 1 and parts[0] in (pid, pdir):
                    parts = parts[1:]
                target = os.path.join(dest, *parts)
                os.makedirs(os.path.dirname(target), exist_ok=True)
                with zf.open(member) as src, open(target, "wb") as dst:
                    shutil.copyfileobj(src, dst)
        if not os.path.exists(os.path.join(dest, "main.wasm")):
            raise SystemExit(f"插件 {pid} 解压后缺少 main.wasm")
        with open(marker, "w", encoding="utf-8") as mf:
            json.dump({"id": pid, "tag": p["tag"], "asset": p["asset"], "sha256": got}, mf, indent=2)
        print(f"  [ok]    {pid} {p['tag']} verified")
PY
fi

if [[ "$PLUGINS_ONLY" -eq 1 ]]; then
  exit 0
fi

# 2. 拉取并校验 Linux rclone 内核
echo ">>> 拉取并校验 Linux ${ARCH} rclone 内核（${CORE_MANIFEST}）"
CORE_DIR="$ROOT_DIR/target/release/core"
mkdir -p "$CORE_DIR"
python3 - "$SOURCE_KEY" "$CORE_DIR" "$CORE_MANIFEST" <<'PY'
import hashlib, json, os, shutil, stat, subprocess, sys, tempfile, urllib.request, zipfile

want_source = sys.argv[1]
core_dir = sys.argv[2]
manifest_path = sys.argv[3]
manifest = json.load(open(manifest_path, encoding="utf-8"))
source_key = want_source or manifest["default_source"]
if source_key not in manifest["sources"]:
    raise SystemExit(f"未知内核来源: {source_key}")
src = manifest["sources"][source_key]

if not src["asset_url"].startswith(src["asset_url_prefix"]):
    raise SystemExit("asset_url 不在 asset_url_prefix 前缀内")
if not src["license_url"].startswith(src["license_url_prefix"]):
    raise SystemExit("license_url 不在 license_url_prefix 前缀内")

def download(url, dest):
    req = urllib.request.Request(url, headers={"User-Agent": "RCGUI-Linux-Build"})
    with urllib.request.urlopen(req, timeout=180) as r, open(dest, "wb") as f:
        shutil.copyfileobj(r, f)

with tempfile.TemporaryDirectory() as td:
    zpath = os.path.join(td, src["asset_name"])
    print(f"  [fetch] {src['version']} <- {src['asset_url']}")
    download(src["asset_url"], zpath)
    got_zip = hashlib.sha256(open(zpath, "rb").read()).hexdigest().lower()
    if got_zip != src["asset_sha256"].lower():
        raise SystemExit(f"内核 zip sha256 不匹配：期望 {src['asset_sha256']}，实际 {got_zip}")

    lic_path = os.path.join(core_dir, "rclone-COPYING.txt")
    download(src["license_url"], lic_path)
    got_lic = hashlib.sha256(open(lic_path, "rb").read()).hexdigest().lower()
    if got_lic != src["license_sha256"].lower():
        raise SystemExit(f"COPYING sha256 不匹配：期望 {src['license_sha256']}，实际 {got_lic}")

    exe_dst = os.path.join(core_dir, src["exe_name"])
    found = False
    with zipfile.ZipFile(zpath) as zf:
        for m in zf.infolist():
            if m.is_dir():
                continue
            if os.path.basename(m.filename) == src["exe_name"]:
                with zf.open(m) as rf, open(exe_dst, "wb") as wf:
                    shutil.copyfileobj(rf, wf)
                found = True
                break
    if not found:
        raise SystemExit(f"内核 zip 内找不到 {src['exe_name']}")

    os.chmod(exe_dst, 0o755)
    ver_line = subprocess.check_output([exe_dst, "version"], text=True).splitlines()[0].strip()
    if ver_line != src["exe_version_output"]:
        raise SystemExit(f"rclone version 不匹配：期望 {src['exe_version_output']!r}，实际 {ver_line!r}")

    exe_sha = hashlib.sha256(open(exe_dst, "rb").read()).hexdigest().lower()
    meta = {
        "source_key": source_key,
        "version": src["version"],
        "asset_name": src["asset_name"],
        "asset_sha256": got_zip,
        "exe_name": src["exe_name"],
        "exe_sha256": exe_sha,
        "exe_bytes": os.path.getsize(exe_dst),
        "exe_version_output": ver_line,
        "license_sha256": got_lic,
    }
    with open(os.path.join(core_dir, ".fetched.json"), "w", encoding="utf-8") as f:
        json.dump(meta, f, indent=2, ensure_ascii=False)
    print(f"  [ok]    {ver_line} (exe sha256 {exe_sha[:12]})")
PY

# 3. 编译 Release 二进制
if [[ "$SKIP_BUILD" -eq 0 ]]; then
  echo ">>> cargo build --release --locked -p rclone-gui --bin rclone-gui"
  cargo build --release --locked -p rclone-gui --bin rclone-gui
fi

BIN="$ROOT_DIR/target/release/rclone-gui"
if [[ ! -x "$BIN" ]]; then
  echo "找不到可执行文件: $BIN" >&2
  exit 1
fi
echo ">>> 验证二进制版本: $("$BIN" --version)"

# 4. 组装便携版目录与 .tar.gz
DIST="$ROOT_DIR/dist"
mkdir -p "$DIST"
STAGE_NAME="RCGUI-${VERSION}-linux-${ARCH}-portable"
STAGE="$DIST/$STAGE_NAME"
rm -rf "$STAGE"
mkdir -p "$STAGE/core" "$STAGE/assets/plugins" "$STAGE/licenses"

cp "$BIN" "$STAGE/rclone-gui"
chmod 0755 "$STAGE/rclone-gui"
cp "$CORE_DIR/rclone" "$STAGE/core/rclone"
chmod 0755 "$STAGE/core/rclone"
cp "$CORE_DIR/.fetched.json" "$STAGE/core/.fetched.json"
cp "$CORE_DIR/rclone-COPYING.txt" "$STAGE/core/rclone-COPYING.txt"
cp "$CORE_DIR/rclone-COPYING.txt" "$STAGE/licenses/rclone-COPYING.txt"
cat > "$STAGE/licenses/NOTICE.txt" <<'EOF'
RCGUI bundles rclone (MIT License, see rclone-COPYING.txt) and pinned WASI plugins.
EOF

for d in crates/app/assets/plugins/*; do
  [[ -d "$d" ]] || continue
  base="$(basename "$d")"
  [[ "$base" == "onerclone" ]] && continue
  cp -R "$d" "$STAGE/assets/plugins/$base"
done

cp docs/assets/brand.svg "$STAGE/rcgui.svg"
cat > "$STAGE/rcgui.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=RCGUI
GenericName=rclone Desktop Frontend
Comment=Native Rust + Slint desktop GUI for rclone
Exec=rclone-gui
Icon=rcgui
Terminal=false
Categories=Network;FileTransfer;Utility;
StartupWMClass=rclone-gui
EOF

cat > "$STAGE/install-desktop.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
ICON_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor/scalable/apps"
mkdir -p "$APP_DIR" "$ICON_DIR"
cp "$DIR/rcgui.svg" "$ICON_DIR/rcgui.svg"
sed "s|^Exec=.*|Exec=\"$DIR/rclone-gui\"|" "$DIR/rcgui.desktop" > "$APP_DIR/rcgui.desktop"
chmod 0644 "$APP_DIR/rcgui.desktop"
echo "已安装桌面快捷方式到 $APP_DIR/rcgui.desktop"
EOF
chmod 0755 "$STAGE/install-desktop.sh"
touch "$STAGE/portable"

TARBALL="$DIST/RCGUI-${VERSION}-linux-${ARCH}-portable.tar.gz"
rm -f "$TARBALL"
tar -C "$DIST" -czf "$TARBALL" "$STAGE_NAME"
echo ">>> 生成便携包: $TARBALL"

# 5. 生成 Debian/Ubuntu .deb 安装包
DEB_OUT="$DIST/RCGUI-${VERSION}-linux-${ARCH}.deb"
if [[ "$SKIP_DEB" -eq 0 ]] && command -v dpkg-deb >/dev/null 2>&1; then
  DEB_ROOT="$DIST/deb-staging"
  rm -rf "$DEB_ROOT"
  mkdir -p "$DEB_ROOT/DEBIAN" \
           "$DEB_ROOT/opt/rcgui/core" \
           "$DEB_ROOT/opt/rcgui/assets/plugins" \
           "$DEB_ROOT/opt/rcgui/licenses" \
           "$DEB_ROOT/usr/bin" \
           "$DEB_ROOT/usr/share/applications" \
           "$DEB_ROOT/usr/share/icons/hicolor/scalable/apps"

  cp "$STAGE/rclone-gui" "$DEB_ROOT/opt/rcgui/rclone-gui"
  cp "$STAGE/core/rclone" "$DEB_ROOT/opt/rcgui/core/rclone"
  cp "$STAGE/core/.fetched.json" "$DEB_ROOT/opt/rcgui/core/.fetched.json"
  cp "$STAGE/core/rclone-COPYING.txt" "$DEB_ROOT/opt/rcgui/core/rclone-COPYING.txt"
  cp -R "$STAGE/assets/plugins/." "$DEB_ROOT/opt/rcgui/assets/plugins/"
  cp -R "$STAGE/licenses/." "$DEB_ROOT/opt/rcgui/licenses/"
  cp "$STAGE/rcgui.svg" "$DEB_ROOT/usr/share/icons/hicolor/scalable/apps/rcgui.svg"
  cp "$STAGE/rcgui.desktop" "$DEB_ROOT/usr/share/applications/rcgui.desktop"

  cat > "$DEB_ROOT/usr/bin/rclone-gui" <<'EOF'
#!/usr/bin/env bash
exec /opt/rcgui/rclone-gui "$@"
EOF
  chmod 0755 "$DEB_ROOT/usr/bin/rclone-gui"

  INSTALLED_KB="$(du -sk "$DEB_ROOT/opt" "$DEB_ROOT/usr" | awk '{s+=$1} END {print s}')"
  cat > "$DEB_ROOT/DEBIAN/control" <<EOF
Package: rcgui
Version: ${VERSION}
Section: net
Priority: optional
Architecture: ${DEB_ARCH}
Installed-Size: ${INSTALLED_KB}
Depends: libc6, libxkbcommon0, libfontconfig1
Recommends: fuse3, xdg-utils
Maintainer: h897105167 <55684602+h897105167@users.noreply.github.com>
Homepage: https://github.com/h897105167/rclone-GUI
Description: Native Rust + Slint desktop GUI for rclone
 Lightweight native desktop frontend for managing rclone remotes,
 file transfers, FUSE mounts, serve endpoints, and WASI plugins.
EOF

  rm -f "$DEB_OUT"
  dpkg-deb --build --root-owner-group "$DEB_ROOT" "$DEB_OUT"
  rm -rf "$DEB_ROOT"
  echo ">>> 生成安装包: $DEB_OUT"
fi

# 6. 生成 Linux SHA256SUMS
SUMS_FILE="SHA256SUMS-linux-${ARCH}"
(
  cd "$DIST"
  FILES=("RCGUI-${VERSION}-linux-${ARCH}-portable.tar.gz")
  if [[ -f "RCGUI-${VERSION}-linux-${ARCH}.deb" ]]; then
    FILES+=("RCGUI-${VERSION}-linux-${ARCH}.deb")
  fi
  sha256sum "${FILES[@]}" > "$SUMS_FILE"
  cat "$SUMS_FILE"
)
