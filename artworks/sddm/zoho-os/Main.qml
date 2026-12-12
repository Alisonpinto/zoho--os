import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: config.color || "#0D0F12"

    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property string errorMessage: ""

    TextConstants { id: textConstants }

    Connections {
        target: sddm
        function onLoginSucceeded() {
            errorMessage = ""
        }
        function onLoginFailed() {
            errorMessage = textConstants.loginFailed || "Authentication failed. Please check your password."
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
        }
    }

    Image {
        id: wallpaper
        anchors.fill: parent
        source: config.background || ""
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    // Subtle dark vignette overlay for contrast
    Rectangle {
        anchors.fill: parent
        color: "#0D0F12"
        opacity: 0.45
    }

    // Top Clock & Date Header
    Column {
        anchors.top: parent.top
        anchors.topMargin: Math.max(40, parent.height * 0.08)
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6

        Text {
            id: clockText
            anchors.horizontalCenter: parent.horizontalCenter
            color: config.textColor || "#F3F5F8"
            font.family: config.font || "Noto Sans"
            font.pixelSize: 56
            font.weight: Font.Bold
            text: Qt.formatTime(new Date(), "hh:mm AP")
        }

        Text {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            color: config.subTextColor || "#9AA3B2"
            font.family: config.font || "Noto Sans"
            font.pixelSize: 16
            text: Qt.formatDate(new Date(), "dddd, MMMM d, yyyy")
        }

        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: {
                var now = new Date()
                clockText.text = Qt.formatTime(now, "hh:mm AP")
                dateText.text = Qt.formatDate(now, "dddd, MMMM d, yyyy")
            }
        }
    }

    // Center ZohoOS Login Card
    Rectangle {
        id: loginCard
        width: 380
        height: cardColumn.implicitHeight + 56
        anchors.centerIn: parent
        radius: 12
        color: config.surfaceColor || "#15181E"
        border.color: config.borderColor || "#2F3542"
        border.width: 1
        opacity: 0.96

        ColumnLayout {
            id: cardColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 28
            spacing: 16

            // ZohoOS Logo & Brand Title
            Image {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 56
                Layout.preferredHeight: 56
                source: config.logo || ""
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: config.distroLabel || "ZohoOS 1.0"
                color: config.subTextColor || "#9AA3B2"
                font.family: config.font || "Noto Sans"
                font.pixelSize: 12
                font.weight: Font.Medium
            }

            // User Selector
            ComboBox {
                id: userSelector
                Layout.fillWidth: true
                Layout.preferredHeight: 38
                model: userModel
                currentIndex: root.userIndex
                textRole: "name"
                onCurrentIndexChanged: root.userIndex = currentIndex

                background: Rectangle {
                    radius: 8
                    color: "#1E222B"
                    border.color: userSelector.activeFocus ? (config.accentColor || "#0067FF") : "#2F3542"
                    border.width: 1
                }
                contentItem: Text {
                    leftPadding: 12
                    text: userSelector.displayText
                    color: config.textColor || "#F3F5F8"
                    font.family: config.font || "Noto Sans"
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    verticalAlignment: Text.AlignVCenter
                }
            }

            // Password Input
            TextField {
                id: passwordInput
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                echoMode: TextInput.Password
                placeholderText: textConstants.password || "Enter password"
                placeholderTextColor: config.subTextColor || "#9AA3B2"
                color: config.textColor || "#F3F5F8"
                font.family: config.font || "Noto Sans"
                font.pixelSize: 14
                leftPadding: 12
                rightPadding: 12
                focus: true

                background: Rectangle {
                    radius: 8
                    color: "#1E222B"
                    border.color: passwordInput.activeFocus ? (config.accentColor || "#0067FF") : "#2F3542"
                    border.width: passwordInput.activeFocus ? 2 : 1
                }

                Keys.onReturnPressed: sddm.login(userSelector.currentText, passwordInput.text, sessionSelector.currentIndex)
                Keys.onEnterPressed: sddm.login(userSelector.currentText, passwordInput.text, sessionSelector.currentIndex)
            }

            // Error Feedback Banner
            Text {
                visible: root.errorMessage.length > 0
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                text: root.errorMessage
                color: config.errorColor || "#E42527"
                font.family: config.font || "Noto Sans"
                font.pixelSize: 12
            }

            // Sign In Button
            Button {
                id: loginButton
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                text: textConstants.login || "Sign In"
                onClicked: sddm.login(userSelector.currentText, passwordInput.text, sessionSelector.currentIndex)

                background: Rectangle {
                    radius: 8
                    color: loginButton.hovered ? "#1A78FF" : (config.accentColor || "#0067FF")
                }
                contentItem: Text {
                    text: loginButton.text
                    color: "#FFFFFF"
                    font.family: config.font || "Noto Sans"
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }

    // Bottom Bar: Session Selector & Power Controls
    RowLayout {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 28
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 36
        anchors.rightMargin: 36

        ComboBox {
            id: sessionSelector
            Layout.preferredWidth: 210
            Layout.preferredHeight: 34
            model: sessionModel
            currentIndex: root.sessionIndex
            textRole: "name"
            onCurrentIndexChanged: root.sessionIndex = currentIndex

            background: Rectangle {
                radius: 8
                color: "#15181E"
                border.color: "#2F3542"
                border.width: 1
            }
            contentItem: Text {
                leftPadding: 10
                text: sessionSelector.displayText
                color: config.subTextColor || "#9AA3B2"
                font.family: config.font || "Noto Sans"
                font.pixelSize: 12
                verticalAlignment: Text.AlignVCenter
            }
        }

        Item { Layout.fillWidth: true }

        Row {
            spacing: 12

            Button {
                visible: sddm.canSuspend
                width: 84
                height: 34
                text: textConstants.suspend || "Sleep"
                onClicked: sddm.suspend()
                background: Rectangle { radius: 8; color: "#15181E"; border.color: "#2F3542"; border.width: 1 }
                contentItem: Text { text: parent.text; color: "#F3F5F8"; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }

            Button {
                visible: sddm.canReboot
                width: 84
                height: 34
                text: textConstants.reboot || "Restart"
                onClicked: sddm.reboot()
                background: Rectangle { radius: 8; color: "#15181E"; border.color: "#2F3542"; border.width: 1 }
                contentItem: Text { text: parent.text; color: "#F3F5F8"; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }

            Button {
                visible: sddm.canPowerOff
                width: 96
                height: 34
                text: textConstants.shutdown || "Shut Down"
                onClicked: sddm.powerOff()
                background: Rectangle { radius: 8; color: "#15181E"; border.color: "#E42527"; border.width: 1 }
                contentItem: Text { text: parent.text; color: "#F3F5F8"; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }
        }
    }
}
