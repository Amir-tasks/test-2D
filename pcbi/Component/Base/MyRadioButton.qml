import QtQuick 2.9
import QtQuick.Controls 2.5
import QtQuick.Window 2.3

RadioButton {
    id: control
    LayoutMirroring.enabled: true
    text: "RadioButton"
    checked: true

    indicator: Rectangle {
        implicitWidth: Screen.width*0.01354 //26
        implicitHeight: Screen.height*0.02407 //26
        x: control.leftPadding
        y: parent.height / 2 - height / 2
        radius: Screen.width*0.00677 //13
        border.color: control.down ? "#17a81a" : "#21be2b"

        Rectangle {
            width: Screen.width*0.007291 //14
            height: Screen.height*0.01296 //14
            x: Screen.width*0.003125 //6
            y: Screen.height*0.0055 //6
            radius: Screen.width*0.00364 //7
            color: control.down ? "#17a81a" : "#21be2b"
            visible: control.checked
        }
    }

    contentItem: Text {
        text: control.text
        font: shabnamFontRegular.name
        opacity: enabled ? 1.0 : 0.3
        color: control.down ? "#17a81a" : "#21be2b"
        verticalAlignment: Text.AlignVCenter
        leftPadding: control.indicator.width + control.spacing
    }
}
