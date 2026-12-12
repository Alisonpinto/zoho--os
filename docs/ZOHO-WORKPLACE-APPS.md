# Zoho Workplace Applications — Linux Compatibility & Integration Guide

ZohoOS integrates all 9 core **Zoho Workplace** applications (plus **Zoho WorkDrive**) into the KDE Plasma desktop under the **Zoho Workplace** application category, with custom ZohoOS vector icons and isolated window management.

---

## 1. Compatibility & Delivery Matrix

| Application | Official Native Linux Client | ZohoOS Default Integration | Notes |
| :--- | :--- | :--- | :--- |
| **Zoho Mail** | Yes (`.deb` / AppImage) | Hybrid (`zoho-app-launcher` -> Native if installed, else Ulaa PWA) | Supports `mailto:` links |
| **Zoho Cliq** | Yes (`.deb` / RPM) | Hybrid (`zoho-app-launcher` -> Native if installed, else Ulaa PWA) | Desktop notifications & tray |
| **Zoho Meeting** | Yes (`.deb` / AppImage) | Hybrid (`zoho-app-launcher` -> Native if installed, else Ulaa PWA) | WebRTC & screen share in Ulaa |
| **Zoho Notebook** | Yes (AppImage / `.deb`) | Hybrid (`zoho-app-launcher` -> Native if installed, else Ulaa PWA) | Offline note sync when native |
| **Zoho Writer** | No (Web / PWA only) | Ulaa Dedicated App Window (`--app=https://writer.zoho.com`) | Not presented as native binary |
| **Zoho Sheet** | No (Web / PWA only) | Ulaa Dedicated App Window (`--app=https://sheet.zoho.com`) | Not presented as native binary |
| **Zoho Show** | No (Web / PWA only) | Ulaa Dedicated App Window (`--app=https://show.zoho.com`) | Not presented as native binary |
| **Zoho Calendar** | No (Web / PWA only) | Ulaa Dedicated App Window (`--app=https://calendar.zoho.com`) | Not presented as native binary |
| **Zoho Connect** | No (Web / PWA only) | Ulaa Dedicated App Window (`--app=https://connect.zoho.com`) | Not presented as native binary |

---

## 2. How Launch Behavior Works (`zoho-app-launcher`)
Each `.desktop` launcher invokes `/usr/local/bin/zoho-app-launcher`:
1. **Native Detection:** For apps that offer official Linux desktop clients (**Mail, Cliq, Meeting, Notebook**), the wrapper checks `/usr/bin/` and `/opt/` first and launches the native client immediately if installed.
2. **Isolated Ulaa App Mode:** For web-only apps (**Writer, Sheet, Show, Calendar, Connect**) or when a native binary is not installed offline, it opens **Zoho Ulaa Browser** in frameless `--app=` PWA mode with a dedicated `--user-data-dir` (`~/.local/share/zoho-os/webapps/<app>`) and distinct `StartupWMClass` so Plasma groups each app separately on the taskbar.

---

## 3. Installing Official Native Linux Clients (Optional)
If you wish to install Zoho's official native Linux desktop packages for Mail, Cliq, Notebook, or Meeting on an internet-connected ZohoOS installation:
1. Download the `.deb` package from Zoho's official Linux download portals (`zoho.com/mail/desktop`, `zoho.com/cliq/desktop`, `zoho.com/notebook/download.html`, `zoho.com/meeting/download.html`).
2. Install with `sudo apt install ./<package>.deb`.
3. Existing ZohoOS desktop shortcuts and taskbar pins will automatically switch to the native binary on next launch.
