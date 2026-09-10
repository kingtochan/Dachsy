#!/bin/bash
set -e

# ==============================================================================
# Dachsy 🐾 - Build & Package Script
# Compiles release binary, bundles resources, signs ad-hoc, and optionally runs.
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

APP_NAME="Dachsy"
APP_BUNDLE="${APP_NAME}.app"
CONTENTS_DIR="${APP_BUNDLE}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"

echo "🐾 Building ${APP_NAME} (Release)..."
swift build -c release

echo "📦 Packaging ${APP_BUNDLE}..."
rm -rf "${APP_BUNDLE}"
mkdir -p "${MACOS_DIR}"
mkdir -p "${RESOURCES_DIR}"

# Copy binary
cp ".build/release/${APP_NAME}" "${MACOS_DIR}/${APP_NAME}"

# Copy resources
if [ -d "Sources/Dachsy/Resources/sausage_dog_scenarios" ]; then
    cp -r "Sources/Dachsy/Resources/sausage_dog_scenarios" "${RESOURCES_DIR}/"
fi

if [ -f "Sources/Dachsy/Resources/AppIcon.icns" ]; then
    cp "Sources/Dachsy/Resources/AppIcon.icns" "${RESOURCES_DIR}/"
fi

# Generate Info.plist
cat > "${CONTENTS_DIR}/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDisplayName</key>
    <string>Dachsy</string>
    <key>CFBundleExecutable</key>
    <string>Dachsy</string>
    <key>CFBundleIdentifier</key>
    <string>com.dachsy.pet</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Dachsy</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.3.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
</dict>
</plist>
EOF

# Code signing
echo "🔏 Signing ${APP_BUNDLE} with ad-hoc signature..."
xattr -cr "${APP_BUNDLE}"
codesign -s - -f --deep "${APP_BUNDLE}"

echo "✅ Build & packaging complete: ${APP_BUNDLE}"

if [ "$1" == "--run" ]; then
    echo "🚀 Launching ${APP_NAME}..."
    open "${APP_BUNDLE}"
fi
