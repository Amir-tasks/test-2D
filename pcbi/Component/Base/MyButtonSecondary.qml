import QtQuick 2.9
import QtGraphicalEffects 1.15
import QtQuick.Window 2.3
import "qrc:/"

Item {
    id: item
    property int widthButton
    property int heightButton
    property int radiusButton : Screen.width*0.00625 //12
    property int widthBorderButton : Screen.width*0.00104 //2
    property int fontPointSize : Screen.width*0.00833 //16
    property int spaceIcon: Screen.width*0.00833 //16
    property int spacingTextIcon: Screen.width*0.00416 //8
    property int sizeIcon : Screen.width*0.0125 //24
    property bool pressedButton: false
    property bool loading: false
    property bool disableButton: false
    property string textButton : ""
    property string sourceIcon : ""
    property string direction: "RTL"
    property color colorTextButton : MyStyle.colorPrimary
    property color bgColorButton : "transparent"
    property color borderColorButton : MyStyle.colorPrimary
    property color hoverColorBgButton : "transparent"
    property color hoverColorTextButton  : MyStyle.colorPrimaryLight
    property color hoverColorBorderButton : MyStyle.colorPrimaryLight
    property color borderActiveColorButton : MyStyle.colorPrimaryLight
    signal btnClicked()

    width: widthButton
    height: heightButton
    activeFocusOnTab: true

    Rectangle{
        id:bgButton
        width: widthButton
        height: heightButton
        radius: radiusButton
        color: bgColorButton
        border.color: (item.activeFocus === true) ? borderActiveColorButton : borderColorButton
        border.width: widthBorderButton
        anchors.centerIn: parent

        Rectangle{
            width: contentBtn.width
            height: parent.height
            anchors.centerIn: parent
            color: "transparent"
            Row{
                id: contentBtn
                layoutDirection: (direction === "RTL") ? Qt.RightToLeft : Qt.LeftToRight
                /*width: parent.width; */height: parent.height
                spacing: spacingTextIcon
                Image {
                    id: loadingImage
                    visible: (loading == true) ? true : false
                    source: "qrc:/Images/loadingWhite.png"
                    width: sizeIcon
                    height: sizeIcon
                    anchors.verticalCenter: parent.verticalCenter
                    NumberAnimation on rotation {
                        from: 0; to: 360; running: loadingImage.visible == true;
                        loops: Animation.Infinite; duration: 1500;
                    }
                }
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

            onClicked: {
                bgButton.color = hoverColorBgButton
                bgButton.width = widthButton - Screen.width*0.00104 //2
                bgButton.height = heightButton - Screen.height*0.00185 //2
                btnTimer.running = true
                btnClicked()
            }
        }
        Timer {
            id:btnTimer
            interval: 100; running: false; repeat: false
            onTriggered: {
                bgButton.width = widthButton + Screen.width*0.00104 //2
                bgButton.height = heightButton + Screen.height*0.00185 //2
            }
        }
    }
    Keys.onPressed: if (event.key === Qt.Key_Return) { btnClicked() }
}
