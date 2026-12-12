var plasma = getApiVersion(1);

var layout = {
    "desktops": [
        {
            "applets": [],
            "config": {
                "/": {
                    "ItemGeometriesHorizontal": "",
                    "formfactor": "0",
                    "immutability": "1",
                    "lastScreen": "0",
                    "wallpaperplugin": "org.kde.image"
                },
                "/Wallpaper/org.kde.image/General": {
                    "Image": "file:///usr/share/wallpapers/Zoho-Dark-ColorLogo/contents/images/1920x1080.png",
                    "FillMode": "2"
                }
            },
            "wallpaperPlugin": "org.kde.image"
        }
    ],
    "panels": [
        {
            "alignment": "center",
            "applets": [
                {
                    "config": {
                        "/": {
                            "immutability": "1"
                        },
                        "/General": {
                            "favoritesPortedToKAstats": "true",
                            "icon": "zoho-start",
                            "systemFavorites": "suspend,hibernate,reboot,shutdown"
                        }
                    },
                    "plugin": "org.kde.plasma.kickoff"
                },
                {
                    "config": {
                        "/": {
                            "immutability": "1"
                        },
                        "/General": {
                            "groupedTaskVisualization": "2",
                            "iconSpacing": "1",
                            "launchers": "applications:ulaa-browser.desktop,applications:zoho-mail.desktop,applications:zoho-workdrive.desktop,applications:org.kde.dolphin.desktop,applications:org.kde.konsole.desktop,applications:systemsettings.desktop",
                            "maxStripes": "1",
                            "showOnlyCurrentDesktop": "false"
                        }
                    },
                    "plugin": "org.kde.plasma.icontasks"
                },
                {
                    "config": {},
                    "plugin": "org.kde.plasma.marginsseparator"
                },
                {
                    "config": {
                        "/": {
                            "immutability": "1"
                        },
                        "/General": {
                            "disabledItems": "org.kde.plasma.vault,org.kde.kscreen,org.kde.plasma.keyboardlayout",
                            "extraItems": "org.kde.plasma.networkmanagement,org.kde.plasma.volume,org.kde.plasma.battery,org.kde.plasma.notifications,org.kde.plasma.bluetooth,org.kde.plasma.clipboard,org.kde.plasma.devicenotifier",
                            "hiddenItems": "org.kde.plasma.bluetooth,org.kde.plasma.clipboard,org.kde.plasma.devicenotifier",
                            "iconSpacing": "1",
                            "knownItems": "org.kde.plasma.networkmanagement,org.kde.plasma.volume,org.kde.plasma.battery,org.kde.plasma.notifications,org.kde.plasma.bluetooth,org.kde.plasma.clipboard,org.kde.plasma.devicenotifier",
                            "scaleIconsToFit": "true",
                            "showAllItems": "false",
                            "shownItems": "org.kde.plasma.networkmanagement,org.kde.plasma.volume,org.kde.plasma.battery,org.kde.plasma.notifications"
                        }
                    },
                    "plugin": "org.kde.plasma.systemtray"
                },
                {
                    "config": {
                        "/": {
                            "immutability": "1"
                        },
                        "/Appearance": {
                            "autoFontAndSize": "true",
                            "dateDisplayFormat": "BesideTime",
                            "dateFormat": "custom",
                            "customDateFormat": "ddd, MMM d",
                            "showSeconds": "Never",
                            "showWeekNumbers": "false",
                            "use24hFormat": "0"
                        }
                    },
                    "plugin": "org.kde.plasma.digitalclock"
                }
            ],
            "config": {
                "/": {
                    "formfactor": "2",
                    "immutability": "1",
                    "lastScreen": "0",
                    "location": "4"
                }
            },
            "height": 44,
            "hiding": "none",
            "location": "bottom",
            "maximumLength": 1920,
            "minimumLength": 1920,
            "offset": 0
        }
    ],
    "serializationFormatVersion": "1"
};

plasma.loadSerializedLayout(layout);
