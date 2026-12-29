// Inicio de sesion con el mismo diseno que la pantalla de bloqueo (hypr/hyprlock.conf):
// panel difuminado a la izquierda y wallpaper nitido a la derecha.
// Colores, nombre e imagenes: carpeta datos/, que actualiza hyde-sddm-sync.
import QtQuick

Rectangle {
    id: root
    width: 1680
    height: 1050
    color: config.surface

    readonly property string fuente: "Fira Sans"
    readonly property string iconos: "JetBrainsMono Nerd Font"
    readonly property color blanco: "#e6ffffff"
    readonly property color pastilla: "#2effffff"
    readonly property color pastillaClara: "#4dffffff"
    readonly property real k: Math.max(0.8, height / 1050)   // tamano segun la pantalla

    property int sesion: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string usuario: userModel.lastUser
    property string nombreReal: ""
    // La foto y el nombre elegidos son de una persona: no se muestran con otra cuenta
    readonly property bool esDueno: usuario !== "" && usuario === String(config.usuario || "")
    readonly property string nombre: (esDueno && config.nombre) ? String(config.nombre) : (nombreReal !== "" ? nombreReal : usuario)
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
            Component.onCompleted: {
                if (index === 0 && root.usuario === "") root.usuario = model.name
                if (model.name === root.usuario) root.nombreReal = model.realName || ""
            }
        }
    }

    Image {
        anchors.fill: parent
        source: "datos/nitido.jpg"
        fillMode: Image.PreserveAspectCrop
        cache: false
        asynchronous: false
    }

    MouseArea { anchors.fill: parent; onClicked: clave.forceActiveFocus() }

    component Texto: Text {
        anchors.horizontalCenter: parent.horizontalCenter
        color: root.blanco
        font { family: root.fuente; weight: Font.DemiBold }
    }
    component Boton: Rectangle {
        id: boton
        property string icono
        signal pulsado()
        width: 44 * root.k; height: width; radius: width / 2
        color: zona.containsMouse ? "#80000000" : "#59000000"
        Text {
            anchors.centerIn: parent
            text: boton.icono
            color: root.blanco
            font { family: root.iconos; pixelSize: 19 * root.k }
        }
        MouseArea {
            id: zona
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: boton.pulsado()
        }
    }

    Item {
        id: panel
        width: Math.round(root.width * 0.34)
        height: root.height
        clip: true

        // Mismo encuadre que el fondo nitido, para que calcen en el borde
        Rectangle { anchors.fill: parent; color: config.surface }
        Image {
            width: root.width
            height: root.height
            source: "datos/panel.png"
            fillMode: Image.PreserveAspectCrop
            smooth: true
            cache: false
            asynchronous: false
        }

        // Las alturas son las de hyprlock.conf, medidas desde el centro
        Texto {
            text: "Welcome!"
            y: root.height * 0.20 - height / 2
            font { pixelSize: 56 * root.k; weight: Font.Bold }
        }
        Texto {
            id: hora
            y: root.height * 0.27 - height / 2
            font { pixelSize: 43 * root.k; weight: Font.Bold }
        }
        Texto {
            id: fecha
            y: root.height * 0.325 - height / 2
            font.pixelSize: 19 * root.k
        }
        Timer {
            interval: 1000; running: true; repeat: true; triggeredOnStart: true
            onTriggered: {
                var d = new Date()
                hora.text = Qt.formatDateTime(d, "HH:mm")
                fecha.text = d.toLocaleDateString(Qt.locale("en_US"), "dddd, MMMM d")
            }
        }

        // Foto, o la inicial si es otra cuenta
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.height * 0.45 - height / 2
            width: 108 * root.k; height: width; radius: width / 2
            color: foto.visible ? "transparent" : config.surface_high
            border { width: 2; color: root.blanco }
            Text {
                anchors.centerIn: parent
                visible: !foto.visible
                text: root.nombre.charAt(0).toUpperCase()
                color: config.primary
                font { family: root.fuente; pixelSize: 52 * root.k; weight: Font.Bold }
            }
            Image {
                id: foto
                anchors.fill: parent
                anchors.margins: 2
                visible: root.esDueno && status === Image.Ready
                source: "datos/avatar.png"
                mipmap: true
                cache: false
                asynchronous: false
            }
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.height * 0.58 - height / 2
            width: 280 * root.k; height: 44 * root.k; radius: height / 2
            color: root.pastilla
            Row {
                anchors.centerIn: parent
                spacing: 8 * root.k
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: String.fromCodePoint(0xF0004)
                    color: root.blanco
                    font { family: root.iconos; pixelSize: 17 * root.k }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.nombre
                    textFormat: Text.PlainText
                    color: root.blanco
                    font { family: root.fuente; pixelSize: 17 * root.k; weight: Font.DemiBold }
                }
            }
        }

        Rectangle {
            id: caja
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.height * 0.64 - height / 2
            width: 280 * root.k; height: 44 * root.k; radius: height / 2
            color: root.pastilla
            border.width: root.mensaje !== "" || root.esperando ? 2 : 0
            border.color: root.mensaje !== "" ? config.error : config.primary

            Text {
                anchors.centerIn: parent
                visible: clave.text === ""
                text: "Password"
                color: root.blanco
                font { family: root.fuente; pixelSize: 16 * root.k }
            }
            TextInput {
                id: clave
                anchors.fill: parent
                anchors.leftMargin: 18; anchors.rightMargin: 18
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                focus: true
                enabled: !root.esperando
                echoMode: TextInput.Password
                passwordCharacter: "●"
                color: root.blanco
                selectionColor: root.pastillaClara
                cursorDelegate: Item {}
                font { family: root.iconos; pixelSize: 14 * root.k; letterSpacing: 4 }
                onTextEdited: root.mensaje = ""
                Keys.onReturnPressed: root.entrar()
                Keys.onEnterPressed: root.entrar()
                Keys.onEscapePressed: text = ""
            }
        }
        Texto {
            anchors.top: caja.bottom
            anchors.topMargin: 12 * root.k
            text: root.mensaje !== "" ? root.mensaje : (keyboard.capsLock ? "Caps Lock is on" : "")
            color: root.mensaje !== "" ? config.error : root.blanco
            font.pixelSize: 15 * root.k
        }

        // Sesion: clic para cambiar
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.height * 0.95 - height / 2
            width: 280 * root.k; height: 30 * root.k
            Repeater {
                id: sesiones
                model: sessionModel
                delegate: Texto {
                    visible: index === root.sesion
                    anchors.verticalCenter: parent.verticalCenter
                    text: model.name
                    font.pixelSize: 15 * root.k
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
    }

    Row {
        anchors { right: parent.right; bottom: parent.bottom; margins: 24 * root.k }
        spacing: 10 * root.k
        Boton { icono: String.fromCodePoint(0xF0904); visible: sddm.canSuspend;  onPulsado: sddm.suspend() }
        Boton { icono: String.fromCodePoint(0xF0709); visible: sddm.canReboot;   onPulsado: sddm.reboot() }
        Boton { icono: String.fromCodePoint(0xF0425); visible: sddm.canPowerOff; onPulsado: sddm.powerOff() }
    }

    Component.onCompleted: clave.forceActiveFocus()
}
