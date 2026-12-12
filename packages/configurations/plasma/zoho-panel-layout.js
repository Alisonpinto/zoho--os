var plasma = getApiVersion(1);

var layout = {
    "desktops": [
        {
            "applets": [
                {
                    "config": {
                        "/": {
                            "backgroundHints": "StandardBackground",
                            "immutability": "1"
                        },
                        "/Appearance": {
                            "autoFontAndSize": "false",
                            "boldText": "true",
                            "customDateFormat": "dddd, MMMM d",
                            "dateDisplayFormat": "BelowTime",
                            "dateFormat": "custom",
                            "fontFamily": "Inter",
                            "fontSize": "26",
                            "fontWeight": "700",
                            "showSeconds": "Never",
                            "showWeekNumbers": "false",
                            "use24hFormat": "0"
                        }
                    },
                    "geometry.height": 120,
                    "geometry.width": 300,
                    "geometry.x": 1580,
                    "geometry.y": 40,
                    "plugin": "org.kde.plasma.digitalclock",
                    "title": "Clock & Calendar"
                },
                {
                    "config": {
                        "/": {
                            "backgroundHints": "StandardBackground",
                            "immutability": "1"
                        },
                        "/Appearance": {
                            "chartFace": "org.kde.ksysguard.linechart",
                            "title": "CPU & Memory",
                            "updateRateLimit": "1000"
                        },
                        "/SensorColors": {
                            "cpu/all/usage": "0,103,255",
                            "memory/physical/usedPercent": "0,168,89"
                        },
                        "/Sensors": {
                            "highPrioritySensorIds": "[\"cpu/all/usage\",\"memory/physical/usedPercent\"]",
                            "lowPrioritySensorIds": "[\"memory/physical/used\",\"memory/physical/total\"]"
                        }
                    },
                    "geometry.height": 150,
                    "geometry.width": 300,
                    "geometry.x": 1580,
                    "geometry.y": 176,
                    "plugin": "org.kde.plasma.systemmonitor",
                    "title": "System Monitor"
                },
                {
                    "config": {
                        "/": {
                            "backgroundHints": "StandardBackground",
                            "immutability": "1"
                        },
                        "/Appearance": {
                            "showPressure": "false",
                            "showTemperatureInCompactMode": "true",
                            "showVisibility": "false",
                            "showWind": "true"
                        },
                        "/Units": {
                            "pressureUnit": "5007",
                            "speedUnit": "9001",
                            "temperatureUnit": "6001",
                            "visibilityUnit": "2007"
                        }
                    },
                    "geometry.height": 130,
                    "geometry.width": 300,
                    "geometry.x": 1580,
                    "geometry.y": 342,
                    "plugin": "org.kde.plasma.weather",
                    "title": "Weather"
                }
            ],
            "config": {
                "/": {
                    "ItemGeometriesHorizontal": "Applet-1:1580,40,300,120,0;Applet-2:1580,176,300,150,0;Applet-3:1580,342,300,130,0;",
                    "formfactor": "0",
                    "immutability": "1",
                    "lastScreen": "0",
                    "wallpaperplugin": "org.kde.image"
                },
                "/Wallpaper/org.kde.image/General": {
                    "FillMode": "2",
                    "Image": "file:///usr/share/wallpapers/Zoho-Dark-ColorLogo"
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
                            "icon": "/usr/share/icons/ZohoOS/apps/256x256/zoho-start.png",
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
                            "customDateFormat": "ddd, MMM d",
                            "dateDisplayFormat": "BesideTime",
                            "dateFormat": "custom",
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
