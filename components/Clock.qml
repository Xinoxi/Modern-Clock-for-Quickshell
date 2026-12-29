import Quickshell
import Quickshell.Wayland
import QtQuick
import ".." as Config

PanelWindow {
    Config.Settings { id: settings }

    anchors.top: settings.anchorTop
    anchors.right: settings.anchorRight
    anchors.left: settings.anchorLeft
    anchors.bottom: settings.anchorBottom
    margins.top: settings.marginTop
    margins.right: settings.marginRight
    margins.left: settings.marginLeft
    margins.bottom: settings.marginBottom

    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "clock-widget"
    WlrLayershell.exclusiveZone: -1
    color: "transparent"

    FontLoader {
        id: topFont
        source: Qt.resolvedUrl("../assets/fonts/" + settings.topFont)
    }

    FontLoader {
        id: bottomFont
        source: Qt.resolvedUrl("../assets/fonts/" + settings.bottomFont)
    }

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    component ClockLine: Text {
        id: label

        property int shadowX: settings.shadowX
        property int shadowY: settings.shadowY

        anchors.horizontalCenter: parent.horizontalCenter
        color: settings.textColor
        font.family: bottomFont.name
        font.letterSpacing: settings.bottomLetterSpacing

        Text {
            z: -1
            x: label.shadowX
            y: label.shadowY
            text: label.text
            font: label.font
            color: settings.shadowColor
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: settings.lineSpacing

        ClockLine {
            text: Qt.formatDate(clock.date, "dddd").toUpperCase()
            font.family: topFont.name
            font.pixelSize: settings.weekdaySize
            font.letterSpacing: settings.weekdayLetterSpacing
            shadowX: settings.weekdayShadowX
            shadowY: settings.weekdayShadowY
        }

        ClockLine {
            text: Qt.formatDate(clock.date, "dd MMM yyyy").toUpperCase()
            font.pixelSize: settings.dateSize
        }

        ClockLine {
            text: "- " + Qt.formatTime(clock.date, "hh:mm") + " -"
            font.pixelSize: settings.timeSize
        }
    }
}
