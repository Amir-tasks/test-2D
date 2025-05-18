import QtQuick 2.0
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import "qrc:/"

//<<<<<<< HEAD
Rectangle {
    id: item

    property color colorNotif
    property string valueTextNotif: "این یک پیام تستی می باشد."

    width: textNotif.width + Screen.width*0.03333 //64
    height: Screen.height*0.02777 //30
    color:  Mystyle.colorBackground
    border.color: colorNotif
    border.width : Screen.width*0.00104 //2

    Text {
        id: textNotif
        anchors.centerIn: parent
        text: valueTextNotif
        color: "white"
    }

    Timer {
        id: timer
        interval: 2000;
        running: false;
        repeat: false
        onTriggered: item.visible = false
    }
    onVisibleChanged: {
        if(visible)
            timer.running = true;

    }
}
