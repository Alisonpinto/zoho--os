# Zoho WorkDrive Integration Guide for ZohoOS

ZohoOS integrates **Zoho WorkDrive** across the desktop, **Dolphin File Manager**, **Zoho Ulaa Browser**, and **Zoho WorkDrive TrueSync** for Linux.

---

## 1. Linux Client Support Overview
Zoho provides two desktop synchronization utilities for Linux (`Ubuntu / Debian` 64-bit):
1. **Zoho WorkDrive TrueSync (Recommended):** Streams Team Folders and My Folders on-demand (`~/Zoho WorkDrive`) without consuming full local disk space until files are opened.
2. **Zoho WorkDrive Desktop Sync:** Traditional two-way local mirror sync for offline access.

Because Zoho distributes TrueSync/Desktop Sync under proprietary terms from its official portal, ZohoOS ships pre-wired hooks (`/usr/local/bin/zoho-workdrive-sync`, XDG autostart, Dolphin Places bookmark, and KIO service menus) plus instant Ulaa PWA access (`https://workdrive.zoho.com`) out of the box.

---

## 2. Account Setup & Client Installation
1. **Immediate Web/PWA Access:** Launch **Zoho WorkDrive** from the Kickoff menu or pinned taskbar icon to sign in with your Zoho / OneAuth credentials in an isolated Ulaa app window.
2. **Enable Native TrueSync (Two-Way & On-Demand Sync):**
   - Download the official Linux `.deb` or `.AppImage` installer from `https://www.zoho.com/workdrive/desktop-sync.html`.
   - Install via `sudo apt install ./ZohoWorkDriveTrueSync*.deb` (or place the executable AppImage at `~/Applications/ZohoWorkDriveTrueSync.AppImage`).
   - Run `zoho-workdrive-sync` (or log out and back in—autostart is pre-configured via `/etc/xdg/autostart/zoho-workdrive-sync.desktop`).
   - Complete OAuth sign-in in Ulaa and select `~/Zoho WorkDrive` as your local mount/sync root.

---

## 3. Dolphin File Manager Integration
- **Places Sidebar Bookmark:** `Zoho WorkDrive` (`~/Zoho WorkDrive`, styled with the custom green `folder-cloud` icon) is pinned in Dolphin's **Places** panel and KDE file dialogs.
- **Right-Click Context Menu:** Right-click any file or folder in Dolphin → **Zoho WorkDrive** → **Copy to Zoho WorkDrive Folder** or **Open Zoho WorkDrive in Ulaa**.

---

## 4. Verification Checklist
1. Open **Dolphin** and confirm **Zoho WorkDrive** appears in the left **Places** sidebar with the green cloud folder icon.
2. Right-click a test file in Dolphin and select **Zoho WorkDrive → Copy to Zoho WorkDrive Folder**; verify it lands in `~/Zoho WorkDrive/`.
3. With TrueSync signed in, verify bidirectional sync by creating a file in `~/Zoho WorkDrive/` and confirming it appears in `https://workdrive.zoho.com` (and vice versa).
