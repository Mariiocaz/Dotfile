import QtQuick
import qs.CustomTheme

// Boton redondeado de los ajustes
Rectangle {
    id: pill
    property string label: ""
    property bool selected: false
    signal clicked()
    implicitWidth: pillText.implicitWidth + 28
    implicitHeight: 36
    radius: 10
    color: selected || pillArea.containsMouse ? Theme.ui_hover : "transparent"
    border.color: selected ? Theme.primary : Theme.ui_line
    Text {
        id: pillText
        anchors.centerIn: parent
        text: pill.label
        font.pixelSize: 13
        font.family: Theme.fontFamily
        color: pill.selected ? Theme.primary : Theme.on_surface
    }
    MouseArea {
        id: pillArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: pill.clicked()
    }
}
