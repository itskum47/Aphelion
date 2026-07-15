#!/bin/bash
set -e

echo "🚀 Building Mac PowerToys for Release..."
swift build -c release

APP_NAME="MacPowerToys"
BUILD_DIR=".build"
RELEASE_DIR="${BUILD_DIR}/release"
APP_DIR="${BUILD_DIR}/${APP_NAME}.app"
CONTENTS_DIR="${APP_DIR}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"

echo "📦 Creating .app bundle structure..."
rm -rf "${APP_DIR}"
mkdir -p "${MACOS_DIR}"
mkdir -p "${RESOURCES_DIR}"

echo "📋 Copying executable..."
cp "${RELEASE_DIR}/MacPowerToysApp" "${MACOS_DIR}/${APP_NAME}"

echo "📝 Generating Info.plist..."
cat > "${CONTENTS_DIR}/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIdentifier</key>
    <string>com.macpowertoys.app</string>
    <key>CFBundleName</key>
    <string>Mac PowerToys</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleVersion</key>
    <string>1.0.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSMinimumSystemVersion</key>
    <string>15.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

echo "📝 Creating PkgInfo..."
echo -n "APPL????" > "${CONTENTS_DIR}/PkgInfo"

echo "📋 Copying resources..."
mkdir -p "${RESOURCES_DIR}"
if [ -f "Resources/AppIcon.icns" ]; then
    cp "Resources/AppIcon.icns" "${RESOURCES_DIR}/AppIcon.icns"
fi

if [ -d "${RELEASE_DIR}/MacPowerToys_MacPowerToysApp.bundle" ]; then
    cp -R "${RELEASE_DIR}/MacPowerToys_MacPowerToysApp.bundle"/* "${RESOURCES_DIR}/" || true
fi

echo "💿 Creating DMG..."
DMG_ROOT="${BUILD_DIR}/dmg_root"
DMG_NAME="${APP_NAME}.dmg"

rm -rf "${DMG_ROOT}"
mkdir -p "${DMG_ROOT}"
cp -R "${APP_DIR}" "${DMG_ROOT}/"
ln -s /Applications "${DMG_ROOT}/Applications"

rm -f "${DMG_NAME}"
hdiutil create -volname "Mac PowerToys" -srcfolder "${DMG_ROOT}" -ov -format UDZO "${DMG_NAME}"

echo "✅ Done! DMG created at: $(pwd)/${DMG_NAME}"
