import QtQuick 2.0
import QtGraphicalEffects 1.15
import QtQuick.Window 2.3
import "qrc:/"

Item {
    id: item
    width: sizeIcon
    height: sizeIcon

    property int sizeIcon : Screen.width*0.0125 //24
    property color colorIcon: "white"
    property string sourceIcon

    Image {
        id: iconButton
        anchors.fill: parent
        anchors.horizontalCenter: parent.horizontalCenter
        source: sourceIcon
        ColorOverlay {
            anchors.fill: iconButton
            source: iconButton
            color: item.colorIcon
        }
    }
}
