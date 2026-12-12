#!/usr/bin/env bash
set -euo pipefail

APP_DIR="/usr/share/applications"
mkdir -p "${APP_DIR}"

ULAA_BIN=$(command -v ulaa-browser || command -v ulaa || echo "/usr/bin/ulaa-browser")

declare -A APPS=(
    ["zoho-mail"]="Zoho Mail|https://mail.zoho.com|zoho-mail|ZohoSuite;Network;Email;Office;|Secure business & personal email"
    ["zoho-writer"]="Zoho Writer|https://writer.zoho.com|zoho-writer|ZohoSuite;Office;WordProcessor;|Cloud word processor"
    ["zoho-sheet"]="Zoho Sheet|https://sheet.zoho.com|zoho-sheet|ZohoSuite;Office;Spreadsheet;|Cloud spreadsheet editor"
    ["zoho-show"]="Zoho Show|https://show.zoho.com|zoho-show|ZohoSuite;Office;Presentation;|Cloud presentation builder"
    ["zoho-workdrive"]="Zoho WorkDrive|https://workdrive.zoho.com|zoho-workdrive|ZohoSuite;Office;FileManager;|Cloud file management & sync"
    ["zoho-cliq"]="Zoho Cliq|https://cliq.zoho.com|zoho-cliq|ZohoSuite;Network;InstantMessaging;|Team messaging & collaboration"
)

for key in "${!APPS[@]}"; do
    IFS='|' read -r name url icon categories comment <<< "${APPS[$key]}"
    cat << DESKTOP > "${APP_DIR}/${key}.desktop"
[Desktop Entry]
Type=Application
Version=1.0
Name=${name}
Comment=${comment}
Exec=${ULAA_BIN} --app=${url}
Icon=${icon}
Terminal=false
Categories=${categories}
StartupNotify=true
DESKTOP
done
