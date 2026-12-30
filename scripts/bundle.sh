#!/bin/sh
# release ビルドを dist/LaunchpadLite.app にまとめ、scripts/sign.sh で署名する。
# 第 1 引数でバージョン(`v1.2.3` か `1.2.3`)を受け取る。省略時は 0.0.0。
set -eu
cd "$(dirname "$0")/.."

# 不正な値ではビルドせず、既存の dist を残して終わる。
arg=${1-}
version=${arg:-0.0.0}
version=${version#v}
case $version in
  *[!0-9.]* | '') false ;;
  *) expr "$version" : '[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*$' >/dev/null ;;
esac || {
  printf 'bundle.sh: バージョンは X.Y.Z か vX.Y.Z で指定する: %s\n' "$arg" >&2
  exit 1
}
echo "bundle.sh: version=$version"

. scripts/clt-sdk.sh
swift build -c release
app=dist/LaunchpadLite.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Frameworks"
bin=$(swift build -c release --show-bin-path)
cp "$bin/LaunchpadLite" "$app/Contents/MacOS/LaunchpadLite"
# ditto は framework の中のシンボリックリンクを保つ。XPCServices はサンドボックスのアプリだけが使うので外す。
ditto "$bin/Sparkle.framework" "$app/Contents/Frameworks/Sparkle.framework"
rm -rf "$app/Contents/Frameworks/Sparkle.framework/XPCServices" "$app/Contents/Frameworks/Sparkle.framework/Versions/B/XPCServices"

# Sparkle(MIT)の著作権表示を配布物に入れる。
mkdir -p "$app/Contents/Resources"
cp .build/artifacts/sparkle/Sparkle/LICENSE "$app/Contents/Resources/Sparkle-LICENSE"

# Resources/AppIcon.png から AppIcon.icns を作る。
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
swift scripts/icon.swift frame Resources/AppIcon.png "$tmp/icon-1024.png"
iconset="$tmp/AppIcon.iconset"
mkdir "$iconset"
for size in 16 32 128 256 512; do
  sips -z "$size" "$size" "$tmp/icon-1024.png" --out "$iconset/icon_${size}x${size}.png" >/dev/null
  double=$((size * 2))
  sips -z "$double" "$double" "$tmp/icon-1024.png" --out "$iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$iconset" -o "$app/Contents/Resources/AppIcon.icns"

cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleIdentifier</key>
  <string>io.github.mosidas.launchpad-lite</string>
  <key>CFBundleName</key>
  <string>LaunchpadLite</string>
  <key>CFBundleShortVersionString</key>
  <string>$version</string>
  <key>CFBundleVersion</key>
  <string>$version</string>
  <key>CFBundleIconFile</key>
  <string>AppIcon</string>
  <key>CFBundleExecutable</key>
  <string>LaunchpadLite</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <!-- このキーが無いと FileManager.displayName(atPath:) がほかのアプリの名前を英語名で返す -->
  <key>CFBundleAllowMixedLocalizations</key>
  <true/>
  <key>LSUIElement</key>
  <true/>
  <key>LSMinimumSystemVersion</key>
  <string>14.0</string>
  <key>SUFeedURL</key>
  <string>https://github.com/mosidas/launchpad-lite/releases/latest/download/appcast.xml</string>
  <key>SUPublicEDKey</key>
  <string>fE7qdng31zfv75IC2Bcfy8/oIsS0inoaqtegkIkjIQg=</string>
  <key>SUEnableAutomaticChecks</key>
  <true/>
</dict>
</plist>
PLIST
scripts/sign.sh "$app"
