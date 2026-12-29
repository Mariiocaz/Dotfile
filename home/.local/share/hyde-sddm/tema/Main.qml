// Inicio de sesion con el mismo aspecto que hyprlock.
// Colores: theme.conf (y theme.conf.user, que se regenera con cada wallpaper)
import QtQuick

Rectangle {
    id: root
    width: 1680
    height: 1050
    color: config.surface

    readonly property string fuente: "JetBrainsMono Nerd Font"
    property int sesion: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string usuario: userModel.lastUser
    property string mensaje: ""
    property bool esperando: false

    function entrar() {
        if (esperando || clave.text === "") return
        esperando = true
        mensaje = ""
        sddm.login(usuario, clave.text, sesion)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.esperando = false
            root.mensaje = "Incorrect password"
            clave.text = ""
            clave.forceActiveFocus()
        }
        function onInformationMessage(message) { root.mensaje = message }
    }

    // Si nunca ha entrado nadie, usa el primer usuario de la lista
    Repeater {
        model: userModel
        delegate: Item {
            Component.onCompleted: if (index === 0 && root.usuario === "") root.usuario = model.name
        }
    }

    Image {
        anchors.fill: parent
        source: "datos/fondo.png"
        fillMode: Image.PreserveAspectCrop
        cache: false
        asynchronous: false
    }
    Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.35 }

    MouseArea { anchors.fill: parent; onClicked: clave.forceActiveFocus() }

    Text {
        id: hora
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -170
        color: config.text_strong
        font { family: root.fuente; pixelSize: 128; bold: true }
    }
    Text {
        id: fecha
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -80
        color: config.text
        font { family: root.fuente; pixelSize: 21 }
    }
    Timer {
        interval: 1000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            var d = new Date()
            hora.text = Qt.formatDateTime(d, "HH:mm")
            fecha.text = d.toLocaleDateString(Qt.locale("en_US"), "dddd, MMMM d")
        }
    }

    Rectangle {
        id: caja
        width: 280; height: 48; radius: 12
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 40
        color: config.surface
        border.width: 2
        border.color: root.mensaje !== "" ? config.error : (root.esperando ? config.primary : config.line)

        Text {
            anchors.centerIn: parent
            visible: clave.text === ""
            text: root.usuario
            color: config.text_strong
            font { family: root.fuente; pixelSize: 16 }
        }
        TextInput {
            id: clave
            anchors.fill: parent
            anchors.leftMargin: 16; anchors.rightMargin: 16
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            focus: true
            enabled: !root.esperando
            echoMode: TextInput.Password
            passwordCharacter: "●"
            color: config.text_strong
            selectionColor: config.line
            cursorDelegate: Item {}
            font { family: root.fuente; pixelSize: 14; letterSpacing: 4 }
            onTextEdited: root.mensaje = ""
            Keys.onReturnPressed: root.entrar()
            Keys.onEnterPressed: root.entrar()
            Keys.onEscapePressed: text = ""
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: caja.bottom
        anchors.topMargin: 14
        text: root.mensaje !== "" ? root.mensaje : (keyboard.capsLock ? "Caps Lock is on" : "")
        color: root.mensaje !== "" ? config.error : config.text
        font { family: root.fuente; pixelSize: 14 }
    }

    // Sesion: clic para cambiar
    Item {
        anchors { left: parent.left; bottom: parent.bottom; margins: 28 }
        width: 320; height: 24
        Repeater {
            id: sesiones
            model: sessionModel
            delegate: Text {
                visible: index === root.sesion
                anchors.verticalCenter: parent.verticalCenter
                text: model.name
                color: config.text
                font { family: root.fuente; pixelSize: 14 }
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (sesiones.count > 0) root.sesion = (root.sesion + 1) % sesiones.count
                clave.forceActiveFocus()
            }
        }
    }

    component Boton: Rectangle {
        property string icono
        signal pulsado()
        width: 42; height: 42; radius: 12
        color: zona.containsMouse ? config.surface_high : config.surface
        border.width: 1; border.color: config.line
        Text {
            anchors.centerIn: parent
            text: parent.icono
            color: config.text
            font { family: root.fuente; pixelSize: 18 }
        }
        MouseArea {
            id: zona
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.pulsado()
        }
    }
    Row {
        anchors { right: parent.right; bottom: parent.bottom; margins: 24 }
        spacing: 10
        Boton { icono: String.fromCodePoint(0xF0904); visible: sddm.canSuspend;  onPulsado: sddm.suspend() }
        Boton { icono: String.fromCodePoint(0xF0709); visible: sddm.canReboot;   onPulsado: sddm.reboot() }
        Boton { icono: String.fromCodePoint(0xF0425); visible: sddm.canPowerOff; onPulsado: sddm.powerOff() }
    }

    Component.onCompleted: clave.forceActiveFocus()
}
