import QtQuick 2.9
import QtGraphicalEffects 1.15
import QtQuick.Window 2.3
import "qrc:/"

Item {
    id:item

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
    property bool enablePressAndHold: false
    property string textButton : ""
    property string sourceIcon : ""
    property string direction: "RTL"
    property color colorTextButton : "white"
    property color bgColorButton : (disableButton === true) ? "gray" : MyStyle.colorPrimary
    property color hoverColorBgButton : MyStyle.colorPrimaryLight
    property color hoverColorTextButton  : "white"
    property color borderColorButton : bgColorButton
    property color borderActiveColorButton : MyStyle.colorPrimaryLight
    property color hoverColorBorderButton : "transparent"
    signal btnClicked()
    signal btnHoverd()
    signal btnExited()
    signal btnEntered()
    width: widthButton
    height: heightButton
    activeFocusOnTab: true

    Timer{
        id: timer
        interval: 100
        running: false;
        repeat: true
        onTriggered: btnClicked()
    }

    Rectangle{
        id: bgButton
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
                layoutDirection: (direction == "RTL") ? Qt.RightToLeft : Qt.LeftToRight
                height: parent.height
                spacing: spacingTextIcon
                Image {
                    id: loadingImage
                    visible: (loading == true) ? true : false
                    source: "qrc:/Images/loadingWhite.png"
                    width: parent.height - Screen.height*0.0277 //30
                    height: parent.height - Screen.height*0.0277 //30
                    anchors.verticalCenter: parent.verticalCenter
                    NumberAnimation on rotation {
                        from: 0; to: 360; running: loadingImage.visible == true;
                        loops: Animation.Infinite; duration: 1500;
                    }
                }
                Image {
                    id: iconButton
                    visible: (sourceIcon == "") ? false : true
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
                    visible: (textButton == "") ? false : true
                    anchors.verticalCenter: parent.verticalCenter
                    text: textButton
                    color: colorTextButton
                    font.styleName: "Medium"
                    font.pointSize: fontPointSize
                }
            }
        }

        MouseArea{
            visible: if(disableButton == true || loading == true){ false }
                     else { true }
            propagateComposedEvents: true
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: {
                bgButton.color = hoverColorBgButton
                iconButton.colorIcon = hoverColorTextButton
                txtButton.color = hoverColorTextButton
                bgButton.border.color = hoverColorBorderButton
                btnEntered()
            }

            onExited: {
                bgButton.color = bgColorButton
                iconButton.colorIcon = colorTextButton
                txtButton.color = colorTextButton
                bgButton.border.color = borderColorButton
                btnExited()
            }

            onHoveredChanged: {
                btnHoverd()
            }

            onClicked: {
                bgButton.color = hoverColorBgButton
                bgButton.width = widthButton-2
                bgButton.height = heightButton-2
                //                btnTimer.running = true
                btnClicked()
            }
            onPressAndHold: {
                if(enablePressAndHold)
                    timer.running = true
            }
            onReleased: {
                bgButton.color = bgColorButton
                if(enablePressAndHold)
                    timer.running = false
            }
        }
        Timer {
            id:btnTimer
            interval: 100; running: false; repeat: false
            onTriggered: {
                bgButton.width = widthButton+2
                bgButton.height = heightButton+2
            }
        }
    }
    Keys.onPressed: if (event.key === Qt.Key_Return) { btnClicked() }
}
