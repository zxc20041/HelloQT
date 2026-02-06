import QtQuick
import QtQuick.Controls 2.15

Window {
    width: 640
    height: 480
    minimumWidth: 360
    minimumHeight: 180
    visible: true
    title: qsTr("Hello World")

    Button {
        id: button
        x: 205
        y: 185
        width: 136
        height: 65
        text: qsTr("Button")

        contentItem: Text {
            text: button.text
            color: "#111111"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        font.pointSize: 12
        icon.color: "#21f445"

        Connections {
            target: button
            function onClicked() {
                console.log("clicked")
                button.text="Hello!"
            }
        }
    }
}

