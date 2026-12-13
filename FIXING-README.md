# Zoho OS - Engineering Fixes

## Issue #36: Zoho applications fail to launch

### Reported problem

Zoho Mail, WorkDrive and Notebook failed to launch inside
the QEMU live environment.

KDE Plasma reported:

    Could not find the program
    /usr/local/bin/zoho-app-launcher

### Root cause

The application generator installed its components into
the build container instead of the target root filesystem.

The rootfs build script subsequently copied only the
.desktop entries. The launcher executable and Workplace
menu files were not transferred into the final rootfs.

### Implemented changes

- Made create-zoho-apps.sh accept an explicit target rootfs.
- Added validation for the target filesystem.
- Prevented accidental installation into the host root.
- Installed zoho-app-launcher directly into target rootfs.
- Preserved executable permissions (0755).
- Installed all ten desktop entries directly into rootfs.
- Installed Workplace directory and menu definitions
  directly into rootfs.
- Added a mandatory launcher existence check to the build.

### Removed implementation

- Removed installation of generated application files
  into the build container's system directories.
- Removed the wildcard copying of generated desktop entries.
- Removed the wildcard deletion of container desktop entries.
- Removed suppression of desktop-entry copy failures.

### Preserved architecture

- Ubuntu base and APT package management.
- KDE Plasma, Wayland and SDDM.
- Existing Zoho application definitions and URLs.
- Existing native-client detection.
- Existing Ulaa application-window fallback.
- Existing WorkDrive synchronization wrapper.
- Calamares and ISO mastering pipeline.
- Existing desktop branding and artwork.

### Validation requirements

- Both modified Bash scripts pass syntax validation.
- Generator installs successfully into a temporary rootfs.
- All ten desktop entries are present.
- Every desktop entry references the expected launcher.
- Launcher exists and has executable permissions.
- Workplace menu files match repository sources.
- Repeated generator execution succeeds.
- Missing and unsafe rootfs arguments are rejected.

### Final acceptance criteria

- Generate a fresh ISO.
- Boot the ISO inside QEMU.
- Verify all ten Zoho applications launch.
- Verify application menu categorization.
- Verify native-client fallback to Ulaa.

Runtime verification remains pending until a fresh ISO
has been built and tested.

### Status

Source-level fix. No architecture changes or new
runtime dependencies introduced.
