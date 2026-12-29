import QtQuick

QtObject {
    // ┌─────────────────────────────────────┐
    // │              Position               │
    // ├─────────────────────────────────────┤
    // │ Active sides (true/false)           │
    // │ All four active center the clock.   │
    // │ For top left, disable bottom/right. │
    // └─────────────────────────────────────┘
    property bool anchorTop: true
    property bool anchorRight: true
    property bool anchorLeft: true
    property bool anchorBottom: true

    //--Margins--
    // Distance from each active screen edge in pixels.
    property int marginTop: 0
    property int marginRight: 0
    property int marginLeft: 0
    property int marginBottom: 0

    //--Colors--
    // Use #RRGGBB, e.g. "#ffffff" for white or "#ffd700" for gold.
    property color textColor: "#ffffff"

    //--Shadows--
    // #AARRGGBB: "#55000000" is translucent black. Use "transparent" to hide shadows.
    // Positive X moves right, positive Y moves down (in pixels).
    property color shadowColor: "#55000000"
    property int shadowX: 1
    property int shadowY: 1
    property int weekdayShadowX: 2
    property int weekdayShadowY: 2

    //--Fonts--
    // Choose a filename from assets/fonts/ for each line group.
    ////////////////////////////////////////////////////////////////
    // Anurati.otf | BEYNO.otf | Azedo-Bold.otf | Elianto-Regular.otf
    // InstrumentSerif-Regular.ttf | Poppins.ttf
    // VarelaRound-Regular.ttf | Lato-Italic.ttf
    ////////////////////////////////////////////////////////////////
    property string topFont: "Anurati.otf"    // Weekday
    property string bottomFont: "Poppins.ttf" // Date and time

    //--Font sizes (px)--
    property int weekdaySize: 90
    property int dateSize: 20
    property int timeSize: 18

    //--Spacing (px)--
    property int lineSpacing: 4
    property int weekdayLetterSpacing: 10
    property int bottomLetterSpacing: 0

    //--Editor--
    property bool editorEnabled: true       // Allow "qs ipc call clock edit".
    property bool restoreSavedLayout: true  // Apply the saved layout at startup.
    property bool showEditGrid: true        // Decorative only, no snapping.
    property int gridSpacing: 48            // Distance between grid lines in pixels.
    property real gridOpacity: 0.12         // From 0 (invisible) to 1 (opaque).
    property color editorAccentColor: "#81c5ff" // Frame, handles and Done button.

    // Scale limits relative to the font sizes above. The clock must fit the screen.
    property real minScale: 0.5
    property real maxScale: 3.0
}
