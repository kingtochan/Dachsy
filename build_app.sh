#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

app_name="Dachsy"
build_bundle=".build/$app_name.app"
app_bundle="$app_name.app"
contents_dir="$build_bundle/Contents"

if [[ "${1:-}" != "" && "${1:-}" != "--run" ]]; then
    echo "Usage: $0 [--run]" >&2
    exit 2
fi

echo "🐾 Building $app_name (Release)..."
swift build -c release

echo "📦 Packaging $app_bundle..."
rm -rf "$build_bundle" "$app_bundle"
mkdir -p "$contents_dir/MacOS" "$contents_dir/Resources"
cp ".build/release/$app_name" "$contents_dir/MacOS/$app_name"
cp AppInfo.plist "$contents_dir/Info.plist"
cp -R Sources/Dachsy/Resources/. "$contents_dir/Resources/"

echo "🔏 Signing $app_bundle with an ad-hoc signature..."
xattr -cr "$build_bundle"
codesign -s - -f --deep "$build_bundle"
codesign --verify --deep --strict "$build_bundle"
mv "$build_bundle" "$app_bundle"

echo "✅ Build and packaging complete: $app_bundle"

if [[ "${1:-}" == "--run" ]]; then
    echo "🚀 Launching $app_name..."
    open "$app_bundle"
fi
