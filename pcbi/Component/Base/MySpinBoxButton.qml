import QtQuick 2.9
import QtGraphicalEffects 1.15
import QtQuick.Window 2.15
import "qrc:/"

Item {
    property int widthButton
    property int heightButton
    property int radiusButton : Screen.width*0.00625 //12
    property int widthBorderButton : 0
    property int fontPointSize : Screen.width*0.0083 //16
    property int spaceIcon: Screen.width*0.0083 //16
    property int spacingTextIcon: Screen.width*0.00416 //8
    property int sizeIcon: widthButton - Screen.width*0.0083 //16
    property bool pressedButton: false
    property bool unclick: false
    property string textButton : ""
    property string sourceIcon : ""
    property string direction: "RTL"
    property color colorTextButton : "white"
    property color bgColorButton : MyStyle.colorPrimary
    property color hoverColorBgButton : MyStyle.colorPrimaryLight
    property color hoverColorTextButton  : "white"
    property color borderColorButton : MyStyle.colorPrimary
    property color hoverColorBorderButton : "transparent"
    property color pressedColorBgButton: MyStyle.colorPrimaryDark
    signal btnClicked()
    signal btnPressed()
    signal btnReleased()
    signal btnPressedAndHold()


    width: widthButton
    height: heightButton

    Timer{
        id: timer
        interval: 100
        running: false;
        repeat: true
        onTriggered: (unclick == false) ? btnClicked() : {}
    }

    Rectangle{
        id:bgButton
        width: widthButton
        height: heightButton
        radius: radiusButton
        color: bgColorButton
        border.color: borderColorButton
        border.width: widthBorderButton

        Rectangle{
            width: if(sourceIcon === "") txtButton.width
                   else if (textButton === "") iconButton.width
                   else if ( sourceIcon != "" || textButton != "") txtButton.width + iconButton.width + Screen.width*0.00416 //8
            height: parent.height
            anchors.centerIn: parent
            color: "transparent"
            Row{
                layoutDirection: if(direction === "RTL") Qt.RightToLeft
                                 else if(direction === "LTR") Qt.LeftToRight
                width: parent.width; height: parent.height
                spacing: spacingTextIcon
                Image {
                    id: iconButton
                    visible: (sourceIcon === "") ? false : true
                    width: sizeIcon
                    height: sizeIcon
                    anchors.verticalCenter: parent.verticalCenter
                    source: sourceIcon
                    property color colorIcon: colorTextButton
                    ColorOverlay {
                        anchors.fill: iconButton
                        source: iconButton
                        color: iconButton.colorIcon
                    }
                }
                Text {
                    id: txtButton
                    visible: (textButton === "") ? false : true
                    anchors.verticalCenter: parent.verticalCenter
                    text: textButton
                    color: colorTextButton
                    font.styleName: "Medium"
                    font.pointSize: fontPointSize
                }
            }
        }

        MouseArea{
            propagateComposedEvents: true
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: {
                bgButton.color = hoverColorBgButton
                iconButton.colorIcon = hoverColorTextButton
                txtButton.color = hoverColorTextButton
                bgButton.border.color = hoverColorBorderButton
            }

            onExited: {
                bgButton.color = bgColorButton
                iconButton.colorIcon = colorTextButton
                txtButton.color = colorTextButton
                bgButton.border.color = borderColorButton
            }
            onPressAndHold: {
                timer.running = true
                btnPressedAndHold()
            }
            onPressed: {
                bgButton.color = pressedColorBgButton
                btnPressed()
            }
            onReleased: {
                bgButton.color = bgColorButton
                timer.running = false
                btnReleased()
            }
            onClicked: {
                btnClicked()
            }
        }

    }
}
