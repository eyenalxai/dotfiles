import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property string glyph: ""
    property string label: ""
    required property color foreground
    required property color activeColor
    required property color hoverColor
    property bool active: false
    property int maxLabelWidth: 160
    property bool interactive: true

    signal activated()
    signal secondaryActivated()
    signal tertiaryActivated()
    signal wheelScrolled(int delta)

    readonly property bool hasLabel: root.label.length > 0
    readonly property bool hovered: mouseArea.containsMouse

    implicitHeight: 26
    implicitWidth: Math.max(30, content.implicitWidth + 18)
    radius: 6
    color: root.active ? root.activeColor : (root.hovered ? root.hoverColor : "transparent")

    Behavior on color {
        ColorAnimation { duration: 120 }
    }

    RowLayout {
        id: content
        anchors.centerIn: parent
        spacing: 6

        Text {
            id: glyphText
            text: root.glyph
            visible: root.glyph.length > 0
            color: root.foreground
            font.family: "GeistMono Nerd Font"
            font.pixelSize: 15
            Layout.alignment: Qt.AlignVCenter
        }

        Text {
            id: labelText
            text: root.label
            visible: root.hasLabel
            color: root.foreground
            font.family: "GeistMono Nerd Font"
            font.pixelSize: 12
            elide: Text.ElideRight
            maximumLineCount: 1
            Layout.maximumWidth: root.maxLabelWidth
            Layout.alignment: Qt.AlignVCenter
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        enabled: root.interactive
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

        onClicked: (event) => {
            if (event.button === Qt.RightButton) {
                root.secondaryActivated();
            } else if (event.button === Qt.MiddleButton) {
                root.tertiaryActivated();
            } else {
                root.activated();
            }
        }

        onWheel: (wheel) => {
            root.wheelScrolled(wheel.angleDelta.y);
            wheel.accepted = true;
        }
    }
}
