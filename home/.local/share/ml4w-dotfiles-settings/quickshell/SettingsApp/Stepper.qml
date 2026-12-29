import QtQuick
import QtQuick.Layouts
import qs.CustomTheme

// Numero con botones para bajarlo y subirlo
ColumnLayout {
    id: stepper
    property string label: ""
    property int max: 10
    property int step: 1
    property int value: 0
    signal changed(int newValue)
    Layout.fillWidth: true
    spacing: 6
    Text {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: stepper.label
        font.pixelSize: 12
        font.family: Theme.fontFamily
        color: Theme.ui_text
    }
    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: 6
        PillButton {
            label: "-"; opacity: stepper.value > 0 ? 1 : 0.4
            onClicked: if (stepper.value > 0) stepper.changed(Math.max(0, stepper.value - stepper.step))
        }
        Text {
            Layout.preferredWidth: 32
            horizontalAlignment: Text.AlignHCenter
            text: stepper.value
            font.pixelSize: 15; font.bold: true
            font.family: Theme.fontFamily
            color: Theme.on_surface
        }
        PillButton {
            label: "+"; opacity: stepper.value < stepper.max ? 1 : 0.4
            onClicked: if (stepper.value < stepper.max) stepper.changed(Math.min(stepper.max, stepper.value + stepper.step))
        }
    }
}
