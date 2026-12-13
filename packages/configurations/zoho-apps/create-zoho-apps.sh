#!/usr/bin/env bash
set -euo pipefail

# Require an explicit target filesystem.
if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <target-rootfs>" >&2
    exit 1
fi

TARGET_ROOT="$(realpath -e -- "$1")"

if [[ ! -d "${TARGET_ROOT}" || "${TARGET_ROOT}" == "/" ]]; then
    echo "ERROR: Invalid or unsafe target rootfs." >&2
    exit 1
fi

APP_DIR="${TARGET_ROOT}/usr/share/applications"
DIR_PATH="${TARGET_ROOT}/usr/share/desktop-directories"
MENU_PATH="${TARGET_ROOT}/etc/xdg/menus/applications-merged"
BIN_DIR="${TARGET_ROOT}/usr/local/bin"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

mkdir -p "${APP_DIR}" "${DIR_PATH}" "${MENU_PATH}" "${BIN_DIR}"

install -m 0755 "${SCRIPT_DIR}/zoho-app-launcher" "${BIN_DIR}/zoho-app-launcher"
install -m 0644 "${SCRIPT_DIR}/zoho-workplace.directory" "${DIR_PATH}/zoho-workplace.directory"
install -m 0644 "${SCRIPT_DIR}/zoho-workplace.menu" "${MENU_PATH}/zoho-workplace.menu"

# Format: key|Name|URL|Icon|WMClass|Categories|Comment|MimeType
declare -A APPS=(
    ["zoho-mail"]="Zoho Mail|https://mail.zoho.com|zoho-mail|ZohoMail|ZohoWorkplace;Network;Email;Office;|Secure business & personal email (Native/Ulaa)|x-scheme-handler/mailto;"
    ["zoho-cliq"]="Zoho Cliq|https://cliq.zoho.com|zoho-cliq|ZohoCliq|ZohoWorkplace;Network;InstantMessaging;|Team messaging & collaboration (Native/Ulaa)|"
    ["zoho-meeting"]="Zoho Meeting|https://meeting.zoho.com|zoho-meeting|ZohoMeeting|ZohoWorkplace;Network;VideoConference;|Video conferencing & webinars (Native/Ulaa)|"
    ["zoho-writer"]="Zoho Writer|https://writer.zoho.com|zoho-writer|ZohoWriter|ZohoWorkplace;Office;WordProcessor;|Cloud word processor (Ulaa Web App)|"
    ["zoho-sheet"]="Zoho Sheet|https://sheet.zoho.com|zoho-sheet|ZohoSheet|ZohoWorkplace;Office;Spreadsheet;|Cloud spreadsheet editor (Ulaa Web App)|"
    ["zoho-show"]="Zoho Show|https://show.zoho.com|zoho-show|ZohoShow|ZohoWorkplace;Office;Presentation;|Cloud presentation builder (Ulaa Web App)|"
    ["zoho-notebook"]="Zoho Notebook|https://notebook.zoho.com|zoho-notebook|ZohoNotebook|ZohoWorkplace;Office;Utility;|Cross-platform notes & digital notebooks (Native/Ulaa)|"
    ["zoho-calendar"]="Zoho Calendar|https://calendar.zoho.com|zoho-calendar|ZohoCalendar|ZohoWorkplace;Office;Calendar;|Online scheduling & team calendars (Ulaa Web App)|"
    ["zoho-connect"]="Zoho Connect|https://connect.zoho.com|zoho-connect|ZohoConnect|ZohoWorkplace;Network;Office;|Enterprise intranet & team collaboration (Ulaa Web App)|"
    ["zoho-workdrive"]="Zoho WorkDrive|https://workdrive.zoho.com|zoho-workdrive|ZohoWorkDrive|ZohoWorkplace;Office;FileManager;|Cloud file management & sync (Ulaa Web App)|"
)

for key in "${!APPS[@]}"; do
    IFS='|' read -r name url icon wmclass categories comment mimetype <<< "${APPS[$key]}"
    cat << DESKTOP > "${APP_DIR}/${key}.desktop"
[Desktop Entry]
Type=Application
Version=1.0
Name=${name}
Comment=${comment}
Exec=/usr/local/bin/zoho-app-launcher ${key} ${url} ${wmclass}
Icon=${icon}
Terminal=false
Categories=${categories}
StartupWMClass=${wmclass}
StartupNotify=true
${mimetype:+MimeType=${mimetype}}
DESKTOP
done

update-desktop-database "${APP_DIR}" 2>/dev/null || true
