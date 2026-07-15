#!/bin/bash
set -e

APP_NAME="Mac PowerToys"
DMG_NAME="MacPowerToys.dmg"
APP_DIR="${APP_NAME}.app"
VOL_NAME="Mac PowerToys"
STAGING_DIR="dmg_staging"

if [ ! -d "${APP_DIR}" ]; then
    echo "Error: ${APP_DIR} not found. Run build_app.sh first."
    exit 1
fi

echo "Preparing staging directory..."
rm -rf "${STAGING_DIR}"
mkdir -p "${STAGING_DIR}"
cp -R "${APP_DIR}" "${STAGING_DIR}/"
ln -s /Applications "${STAGING_DIR}/Applications"

echo "Creating DMG..."
rm -f "${DMG_NAME}"
hdiutil create -volname "${VOL_NAME}" -srcfolder "${STAGING_DIR}" -ov -format UDZO "${DMG_NAME}"

echo "Cleaning up staging directory..."
rm -rf "${STAGING_DIR}"

echo "DMG creation complete: ${DMG_NAME}"
