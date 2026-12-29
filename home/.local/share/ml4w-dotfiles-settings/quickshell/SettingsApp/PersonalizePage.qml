import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import qs.CustomTheme

// Primera pagina de los ajustes: lo que mas se cambia, sin editar archivos.
// Los cambios los hace ml4w/scripts/hyde-personalize.
Flickable {
    id: page
    clip: true
    contentHeight: cards.implicitHeight
    boundsBehavior: Flickable.StopAtBounds

    readonly property string script: Quickshell.env("HOME") + "/.config/ml4w/scripts/hyde-personalize"
    readonly property string cacheDir: "file://" + Quickshell.env("HOME") + "/.cache/ml4w/hyprland-dotfiles/"
    property var info: ({ name: "", photo: false, dark: true, bar: "" })
    readonly property var defaultLook: ({ border: 2, gaps: 8, rounding: 10 })
    property var look: defaultLook
    readonly property bool lookIsDefault: look.border === defaultLook.border && look.gaps === defaultLook.gaps && look.rounding === defaultLook.rounding

    function refresh() { Theme.reloadTheme(); status.running = false; status.running = true }
    function run(args) {
        if (action.running) return
        action.command = [script].concat(args)
        action.running = true
    }
    // Vuelve a leer las imagenes, que cambian sin cambiar de nombre
    function reloadImages() {
        avatar.source = ""; avatar.source = cacheDir + "avatar.png"
        wall.source = ""; wall.source = cacheDir + "square_wallpaper.png"
    }

    Process {
        id: status
        command: [page.script, "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { page.info = JSON.parse(this.text) } catch (e) { return }
                if (!lookTimer.running)
                    page.look = { border: page.info.border, gaps: page.info.gaps, rounding: page.info.rounding }
                if (!nameInput.activeFocus) nameInput.text = page.info.name
                page.reloadImages()
            }
        }
    }
    Process { id: action; onExited: page.refresh() }
    // Aparte, para que el selector abierto no bloquee los demas botones
    Process { id: picker; command: [page.script, "photo"]; onExited: page.refresh() }
    function pickPhoto() { if (!picker.running) picker.running = true }
    // Espera un momento, para juntar varios clics seguidos en un solo cambio
    Timer {
        id: lookTimer
        interval: 150
        onTriggered: action.running ? restart() : page.run(["look", page.look.border, page.look.gaps, page.look.rounding])
    }
    function changeLook(key, value) {
        var next = Object.assign({}, look)
        next[key] = value
        look = next
        lookTimer.restart()
    }
    function resetLook() { look = defaultLook; lookTimer.restart() }
    // El wallpaper y los colores tardan unos segundos en aplicarse
    Timer {
        id: later
        property int left: 0
        interval: 2500; repeat: true
        onTriggered: { page.refresh(); if (--left <= 0) stop() }
        function begin() { left = 4; restart() }
    }
    Component.onCompleted: refresh()

    component Card: Rectangle {
        Layout.fillWidth: true
        implicitHeight: 76
        color: Theme.background
        radius: 10
        border.color: Theme.ui_line
    }
    component Title: Text {
        Layout.fillWidth: true
        font.pixelSize: 16; font.bold: true
        font.family: Theme.fontFamily
        color: Theme.ui_text
    }
    component Hint: Text {
        Layout.fillWidth: true
        font.pixelSize: 12
        font.family: Theme.fontFamily
        color: Theme.ui_text
    }
    ColumnLayout {
        id: cards
        width: page.width
        spacing: 12

        // --- Foto y nombre
        Card {
            implicitHeight: 136
            RowLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 18

                Image {
                    id: avatar
                    Layout.preferredWidth: 100
                    Layout.preferredHeight: 100
                    sourceSize: Qt.size(200, 200)
                    cache: false
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.pickPhoto()
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Hint { text: "Your name, press Enter to save" }
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 38
                        radius: 10
                        color: "transparent"
                        border.color: nameInput.activeFocus ? Theme.primary : Theme.ui_line
                        TextInput {
                            id: nameInput
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            verticalAlignment: TextInput.AlignVCenter
                            clip: true
                            maximumLength: 40
                            color: Theme.on_surface
                            selectionColor: Theme.ui_hover
                            selectedTextColor: Theme.on_surface
                            font.pixelSize: 14
                            font.family: Theme.fontFamily
                            onAccepted: { focus = false; page.run(["name", text]) }
                            Keys.onEscapePressed: { focus = false; text = page.info.name }
                        }
                    }
                    RowLayout {
                        spacing: 8
                        PillButton { label: "Choose photo"; onClicked: page.pickPhoto() }
                        PillButton { label: "Remove"; visible: page.info.photo; onClicked: page.run(["photo-remove"]) }
                    }
                }
            }
        }

        // --- Wallpaper
        Card {
            RowLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 14
                Image {
                    id: wall
                    Layout.preferredWidth: 48
                    Layout.preferredHeight: 48
                    sourceSize: Qt.size(96, 96)
                    fillMode: Image.PreserveAspectCrop
                    cache: false
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Title { text: "Wallpaper" }
                    Hint { text: "Colors follow it" }
                }
                PillButton { label: "Random"; onClicked: { page.run(["wallpaper-random"]); later.begin() } }
                PillButton { label: "Choose"; onClicked: { page.run(["wallpaper"]); later.begin() } }
            }
        }

        // --- Claro u oscuro
        Card {
            RowLayout {
                anchors.fill: parent
                anchors.margins: 18
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Title { text: "Mode" }
                    Hint { text: "Light or dark windows and panels" }
                }
                PillButton { label: "Light"; selected: !page.info.dark
                             onClicked: if (page.info.dark) { page.run(["mode"]); later.begin() } }
                PillButton { label: "Dark"; selected: page.info.dark
                             onClicked: if (!page.info.dark) { page.run(["mode"]); later.begin() } }
            }
        }

        // --- Barra
        Card {
            RowLayout {
                anchors.fill: parent
                anchors.margins: 18
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Title { text: "Bar style" }
                    Hint { text: "Top bar colors" }
                }
                Repeater {
                    model: [{ id: "minimal", label: "Minimal" }, { id: "default", label: "Wallpaper" }, { id: "catppuccin", label: "Catppuccin" }]
                    PillButton {
                        required property var modelData
                        label: modelData.label
                        selected: page.info.bar === modelData.id
                        onClicked: if (!selected) page.run(["bar", modelData.id])
                    }
                }
            }
        }

        // --- Ventanas
        Card {
            implicitHeight: 136
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 8
                RowLayout {
                    Layout.preferredHeight: 28
                    Title { text: "Windows" }
                    PillButton {
                        label: "Reset"
                        implicitHeight: 28
                        visible: !page.lookIsDefault
                        onClicked: page.resetLook()
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Stepper { label: "Border"; value: page.look.border; onChanged: v => page.changeLook("border", v); max: 6 }
                    Stepper { label: "Gaps"; value: page.look.gaps; onChanged: v => page.changeLook("gaps", v); max: 30; step: 2 }
                    Stepper { label: "Rounding"; value: page.look.rounding; onChanged: v => page.changeLook("rounding", v); max: 24; step: 2 }
                }
            }
        }
    }
}
