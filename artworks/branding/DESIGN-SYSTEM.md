# ZohoOS Desktop Design System (v1.0)

## 1. Visual Identity Overview
ZohoOS combines clean enterprise productivity with a modern, distraction-free KDE Plasma Wayland desktop. Every system component, login greeter, installer screen, and custom ZohoOS application follows the tokens defined in this specification.

---

## 2. Color Palette

### Brand & Accent Colors
| Token | Hex | RGB | Usage |
| :--- | :--- | :--- | :--- |
| `--zoho-crimson` | `#E42527` | `228, 37, 39` | Primary brand mark, critical alerts, destructive actions |
| `--zoho-blue` | `#0067FF` | `0, 103, 255` | Primary interactive accent, active focus rings, selected states |
| `--zoho-blue-hover` | `#1A78FF` | `26, 120, 255` | Hover state for primary buttons and active links |
| `--zoho-green` | `#00A859` | `0, 168, 89` | Success states, active network/sync badges |
| `--zoho-amber` | `#F5A623` | `245, 166, 35` | Warnings, battery low, pending updates |

### Dark Theme Surfaces (Default)
| Token | Hex | Role |
| :--- | :--- | :--- |
| `--dark-bg-base` | `#0D0F12` | Desktop backdrop, terminal & deep canvas |
| `--dark-surface-1` | `#15181E` | Application window background, sidebar base |
| `--dark-surface-2` | `#1E222B` | Elevated cards, popovers, headerbars, dock/panel |
| `--dark-surface-3` | `#282D38` | Hover rows, input fields, active tabs |
| `--dark-border` | `#2F3542` | 1px structural dividers & window outlines |
| `--dark-text-primary` | `#F3F5F8` | Primary headings & body text (15.4:1 contrast) |
| `--dark-text-secondary` | `#9AA3B2` | Subtitles, metadata, inactive labels |

### Light Theme Surfaces
| Token | Hex | Role |
| :--- | :--- | :--- |
| `--light-bg-base` | `#F5F7FA` | Canvas & secondary window background |
| `--light-surface-1` | `#FFFFFF` | Primary cards, dialogs, content panes |
| `--light-surface-2` | `#EBEEF3` | Sidebars, toolbars, subtle hover fills |
| `--light-border` | `#DCE1E9` | 1px structural dividers & input borders |
| `--light-text-primary` | `#11141A` | Primary headings & body text (16.8:1 contrast) |
| `--light-text-secondary` | `#5A6475` | Secondary captions & timestamps |

---

## 3. Typography & Font Hierarchy

* **Primary UI Sans-Serif:** `Inter`, `Noto Sans`, `sans-serif`
* **Monospace (Terminal & Code):** `JetBrains Mono`, `Noto Sans Mono`, `monospace`

| Scale Role | Size | Weight | Line Height | Usage |
| :--- | :--- | :--- | :--- | :--- |
| Display / Welcome | `28px` | `700 (Bold)` | `1.2` | First-boot welcome, Calamares hero headers |
| Window / Page Title | `18px` | `600 (SemiBold)` | `1.3` | System Settings headers, app titles |
| Section Heading | `14px` | `600 (SemiBold)` | `1.4` | Card headers, sidebar group labels |
| Body / Default UI | `13px` | `400 (Regular)` | `1.5` | Menus, labels, settings descriptions |
| Caption / Badge | `11px` | `500 (Medium)` | `1.4` | Panel clock subtext, status pills, tooltips |
| Code / Terminal | `13px` | `400 (Regular)` | `1.5` | Konsole default profile & log viewers |

---

## 4. Spacing, Borders, Shadows & Corner Radius

* **Base Grid Unit:** `4px` (`4px`, `8px`, `12px`, `16px`, `24px`, `32px`).
* **Corner Radius Scale:**
  * `4px` (`--radius-sm`): Checkboxes, badges, small tags, scrollbar thumbs.
  * `8px` (`--radius-md`): Buttons, text inputs, menu items, sidebar selection pills.
  * `12px` (`--radius-lg`): Application windows, floating Plasma panels, dialogs, cards.
* **Borders:** `1px solid` using `--dark-border` (`#2F3542`) or `--light-border` (`#DCE1E9`) to maintain crisp edge separation on Wayland compositors without heavy drop shadows.
* **Elevation Shadows:**
  * **Cards / Popovers:** `0 4px 16px rgba(0, 0, 0, 0.28)`
  * **Active Windows / Modals:** `0 12px 36px rgba(0, 0, 0, 0.45)`

---

## 5. Window, Menu & Widget Styling Guidelines

1. **Windows & Headerbars:** Unified titlebar and toolbar (`38px` height) with `12px` top corner radius, right-aligned circular/minimal window controls (Minimize, Maximize, Close with `#E42527` hover highlight), and `1px` bottom separator.
2. **Panels & Menus:** Floating Plasma panel (`44px` height, `8px` screen margin, `12px` corner radius) with subtle translucency (`92%` opacity + background blur). Context menus use `8px` padding and `8px` radius item highlights.
3. **Buttons & Inputs:**
   * **Primary Action:** Solid `--zoho-blue` (`#0067FF`), white `600` text, `34px` height, `8px` radius.
   * **Secondary Action:** `--dark-surface-2` fill with `1px` `--dark-border`, `34px` height, `8px` radius.
   * **Inputs:** `34px` height, `8px` radius, `2px solid #0067FF` focus ring.
4. **Dark & Light Mode Parity:** ZohoOS defaults to **Dark Mode** (`Zoho-Dark-ColorLogo` wallpaper + `#15181E` surfaces) while maintaining full semantic token parity for **Light Mode** (`Zoho-Light` wallpaper + `#FFFFFF` surfaces) with a minimum WCAG AA contrast ratio of `4.5:1` for all text.
