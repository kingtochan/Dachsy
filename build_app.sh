#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

app_name="Dachsy"
app_bundle="$app_name.app"

if [[ "${1:-}" != "" && "${1:-}" != "--run" ]]; then
    echo "Usage: $0 [--run]" >&2
    exit 2
fi

echo "🐾 Building $app_name (Release)..."
swift build -c release

# Stage and sign outside the repository: folders synced by iCloud/File Provider
# (e.g. ~/Documents) keep re-adding Finder metadata, which makes codesign fail.
staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT
build_bundle="$staging/$app_bundle"
contents_dir="$build_bundle/Contents"

echo "📦 Packaging $app_bundle..."
mkdir -p "$contents_dir/MacOS" "$contents_dir/Resources"
cp ".build/release/$app_name" "$contents_dir/MacOS/$app_name"
cp AppInfo.plist "$contents_dir/Info.plist"
cp -R Sources/Dachsy/Resources/. "$contents_dir/Resources/"

echo "🔏 Signing $app_bundle with an ad-hoc signature..."
xattr -cr "$build_bundle"
codesign -s - -f --deep "$build_bundle"
codesign --verify --deep --strict "$build_bundle"

# Only replace the existing app once the new one is built and signed.
rm -rf "$app_bundle"
ditto --noextattr --noqtn "$build_bundle" "$app_bundle"

echo "✅ Build and packaging complete: $app_bundle"

if [[ "${1:-}" == "--run" ]]; then
    echo "🚀 Launching $app_name..."
    open "$app_bundle"
fi
