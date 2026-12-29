pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import ".." as Config

Item {
    id: editor

    required property Config.Settings config
    required property Item content
    property bool editing: false
    property var saved: null
    property var draft: null
    readonly property var layout: editing ? draft : saved
    readonly property Region inputRegion: controls.item ? (controls.item as Controls).region : emptyRegion

    // Keep the border and handles independent of the text scale.
    readonly property int padX: 26
    readonly property int padY: 16
    readonly property real baseWidth: Math.max(1, content.width)
    readonly property real baseHeight: Math.max(1, content.height)
    readonly property real minimum: Math.max(0.01, config.minScale)
    readonly property real maximum: Math.max(minimum, config.maxScale)
    readonly property real clockScale: Math.max(0, Math.min(
        layout ? clamp(layout.scale, minimum, maximum) : 1,
        (width - 2 * padX) / baseWidth, (height - 2 * padY) / baseHeight))
    readonly property real freeX: Math.max(0, width - baseWidth * clockScale - 2 * padX)
    readonly property real freeY: Math.max(0, height - baseHeight * clockScale - 2 * padY)
    readonly property real clockX: padX + (layout ? layout.x * freeX :
        defaultOffset(freeX, config.anchorLeft, config.anchorRight, config.marginLeft, config.marginRight))
    readonly property real clockY: padY + (layout ? layout.y * freeY :
        defaultOffset(freeY, config.anchorTop, config.anchorBottom, config.marginTop, config.marginBottom))

    function clamp(value, low, high) {
        return Math.max(low, Math.min(value, high))
    }

    function defaultOffset(space, start, end, before, after) {
        if (start !== end)
            return clamp(start ? before : space - after, 0, space)
        return clamp(Math.round((space + (start ? before - after : 0)) / 2), 0, space)
    }

    function restore() {
        const text = stateFile.text()
        if (!text && !stateFile.loaded)
            return
        let data
        try {
            data = JSON.parse(text)
        } catch (error) {
            console.warn("Invalid clock layout:", error)
            return
        }
        if (data && typeof data === "object" && !Array.isArray(data) && Object.keys(data).length === 0)
            return
        if (data && Number.isFinite(data.x) && data.x >= 0 && data.x <= 1
                && Number.isFinite(data.y) && data.y >= 0 && data.y <= 1
                && Number.isFinite(data.scale) && data.scale > 0)
            saved = data
        else
            console.warn("Ignoring invalid clock coordinates or scale")
    }

    function finish() {
        saved = draft
        editing = false
    }

    function save() {
        const json = JSON.stringify(draft || {})
        // FileView skips the write and its saved signal for identical text.
        if (stateFile.loaded && stateFile.text() === json)
            finish()
        else
            stateFile.setText(json)
    }

    Component.onCompleted: if (config.restoreSavedLayout) restore()

    FileView {
        id: stateFile
        path: Quickshell.stateDir + "/clock-layout.json"
        printErrors: false
        blockLoading: true
        blockWrites: true
        atomicWrites: true
        onLoadFailed: error => {
            if (error !== FileViewError.FileNotFound)
                console.warn("Cannot read clock layout:", FileViewError.toString(error))
        }
        onSaved: editor.finish()
        onSaveFailed: error => console.warn("Cannot save clock layout:", FileViewError.toString(error))
    }

    IpcHandler {
        target: "clock"

        function edit(): void {
            if (editor.config.editorEnabled && !editor.editing) {
                editor.draft = editor.saved
                editor.editing = true
            }
        }
    }

    Region { id: emptyRegion }

    Loader {
        active: editor.editing && editor.config.showEditGrid
        anchors.fill: parent
        z: -1
        sourceComponent: Canvas {
            opacity: editor.config.gridOpacity
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d")
                const step = Math.max(4, editor.config.gridSpacing)
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = "white"
                ctx.beginPath()
                for (let x = Math.floor(width / 2) % step + 0.5; x < width; x += step) {
                    ctx.moveTo(x, 0)
                    ctx.lineTo(x, height)
                }
                for (let y = Math.floor(height / 2) % step + 0.5; y < height; y += step) {
                    ctx.moveTo(0, y)
                    ctx.lineTo(width, y)
                }
                ctx.stroke()
            }
        }
    }

    Loader {
        id: controls
        anchors.fill: parent
        active: editor.editing
        z: 1
        sourceComponent: Controls {}
    }

    component Controls: Item {
        id: overlay

        // The pointer can leave the moving frame even while the handle owns the grab.
        property bool resizing: false
        readonly property Region region: resizing ? null : frameRegion

        Region {
            id: frameRegion
            x: frame.x + 6
            y: frame.y + 6
            width: frame.width - 12
            height: frame.height - 12
            Region { item: toolbar; radius: 14 }
            Region { x: frame.x; y: frame.y; width: 14; height: 14 }
            Region { x: frame.x + frame.width - 14; y: frame.y; width: 14; height: 14 }
            Region { x: frame.x; y: frame.y + frame.height - 14; width: 14; height: 14 }
            Region { x: frame.x + frame.width - 14; y: frame.y + frame.height - 14; width: 14; height: 14 }
        }

        MouseArea {
            id: frame
            x: editor.clockX - editor.padX
            y: editor.clockY - editor.padY
            width: editor.width - editor.freeX
            height: editor.height - editor.freeY
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            property point grab

            onPressed: mouse => grab = Qt.point(mouse.x, mouse.y)
            onPositionChanged: mouse => {
                if (!pressed) return
                const p = mapToItem(editor, mouse.x, mouse.y)
                editor.place(p.x - grab.x, p.y - grab.y, editor.clockScale)
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 6
                color: "transparent"
                border.color: editor.config.editorAccentColor
                border.width: 2
            }

            Repeater {
                model: 4
                delegate: MouseArea {
                    required property int index
                    acceptedButtons: Qt.LeftButton
                    preventStealing: true
                    readonly property bool rightSide: index % 2 === 1
                    readonly property bool bottomSide: index >= 2
                    property point start
                    property rect initial
                    width: 20
                    height: 20
                    x: rightSide ? frame.width - width : 0
                    y: bottomSide ? frame.height - height : 0
                    cursorShape: rightSide === bottomSide ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor

                    onPressed: mouse => {
                        start = mapToItem(editor, mouse.x, mouse.y)
                        initial = Qt.rect(frame.x, frame.y, frame.width, frame.height)
                        overlay.resizing = true
                    }
                    onReleased: overlay.resizing = false
                    onCanceled: overlay.resizing = false
                    onPositionChanged: mouse => {
                        if (!pressed) return
                        const p = mapToItem(editor, mouse.x, mouse.y)
                        editor.resizeCorner(initial, rightSide, bottomSide, p.x - start.x, p.y - start.y)
                    }

                    Rectangle {
                        width: 14
                        height: 14
                        x: parent.rightSide ? 6 : 0
                        y: parent.bottomSide ? 6 : 0
                        color: Qt.lighter(editor.config.editorAccentColor, 1.45)
                        border.color: editor.config.editorAccentColor
                    }
                }
            }
        }

        Rectangle {
            id: toolbar
            width: Math.min(294, editor.width)
            height: 52
            x: editor.clamp(frame.x + (frame.width - width) / 2, 0, editor.width - width)
            y: frame.y + frame.height + 16 + height <= editor.height
                ? frame.y + frame.height + 16 : Math.max(0, frame.y - height - 16)
            radius: 14
            color: "#dc101722"

            Row {
                anchors.centerIn: parent
                spacing: 8
                Repeater {
                    model: ["Cancel", "Reset", "Done"]
                    delegate: Rectangle {
                        required property string modelData
                        width: (toolbar.width - 36) / 3
                        height: 34
                        radius: 8
                        readonly property color fill: modelData === "Done"
                            ? Qt.darker(editor.config.editorAccentColor, 1.55) : "#262e3b"
                        color: button.containsMouse ? Qt.lighter(fill, 1.25) : fill

                        Text {
                            anchors.centerIn: parent
                            text: parent.modelData
                            color: "white"
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                        }

                        MouseArea {
                            id: button
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (parent.modelData === "Cancel")
                                    editor.editing = false
                                else if (parent.modelData === "Reset")
                                    editor.draft = null
                                else
                                    editor.save()
                            }
                        }
                    }
                }
            }
        }
    }

    // Store fractions of the available travel so both edges survive a screen resize.
    function place(x, y, scale) {
        const dx = width - baseWidth * scale - 2 * padX
        const dy = height - baseHeight * scale - 2 * padY
        draft = {
            x: dx > 0 ? clamp(x / dx, 0, 1) : 0.5,
            y: dy > 0 ? clamp(y / dy, 0, 1) : 0.5,
            scale: scale
        }
    }

    function resizeCorner(rect, right, bottom, dx, dy) {
        const fixedX = right ? rect.x : rect.x + rect.width
        const fixedY = bottom ? rect.y : rect.y + rect.height
        const availableWidth = (right ? width - fixedX : fixedX) - 2 * padX
        const availableHeight = (bottom ? height - fixedY : fixedY) - 2 * padY
        const limit = Math.min(maximum, availableWidth / baseWidth, availableHeight / baseHeight)

        // Project the pointer displacement onto the clock's diagonal.
        const delta = ((right ? dx : -dx) * baseWidth + (bottom ? dy : -dy) * baseHeight)
            / (baseWidth * baseWidth + baseHeight * baseHeight)
        const scale = Math.min(limit, Math.max(minimum, (rect.width - 2 * padX) / baseWidth + delta))
        place(right ? fixedX : fixedX - baseWidth * scale - 2 * padX,
              bottom ? fixedY : fixedY - baseHeight * scale - 2 * padY, scale)
    }
}
