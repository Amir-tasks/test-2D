import QtQuick 2.9
import QtGraphicalEffects 1.15
import QtQuick.Window 2.3
import "qrc:/"
import "qrc:/Component/Base/"

Item {
    id: item

    property int widthButton
    property int heightButton
    property int radiusButton: Screen.width*0.00625 //12
    property int widthBorderButton: 0
    property int fontPointSize: Screen.width*0.00833 //16
    property int spaceIcon: Screen.width*0.00833 //16
    property int sizeIcon: Screen.width*0.0125 //24
    property int spacingTextIcon: Screen.width*0.00416 //8
    property bool pressedButton: false
    property bool loading: false
    property bool disableButton: false
    property string textButton: ""
    property string textEnableButton: ""
    property string sourceIcon: ""
    property string sourceIconEnable: ""
    property string direction: "RTL"
    property color colorTextButton: "white"
    property color bgColorButton: (disableButton === false) ? MyStyle.colorPrimary : "gray" //MyStyle.colorPrimary
    property color hoverColorBgButton: MyStyle.colorPrimaryLight
    property color hoverColorTextButton: "white"
    property color borderColorButton: MyStyle.colorPrimary
    property color hoverColorBorderButton: "transparent"
    property color enableColorButton: MyStyle.colorErorrLight
    property color borderActiveColorButton : MyStyle.colorPrimaryLight
    property color enableHoverColorBgButton: "#f38684"
    signal btnClicked()

    function updatePressed(isPressed) {
        pressedButton = isPressed
        bgButton.color = (isPressed) ? enableColorButton : bgColorButton
        txtButton.text = (isPressed) ? textEnableButton : textButton
        iconButton.colorIcon = (isPressed) ? sourceIconEnable : sourceIcon
    }

    function disableState(enable){
        bgButton.color = (enable) ? "gray" : (pressedButton == true) ? enableColorButton : bgColorButton
        idMousearea.visible = !enable
    }

    width: widthButton
    height: heightButton
    activeFocusOnTab: true

    Rectangle{
        id:bgButton
        width: (pressedButton == true) ? widthButton - Screen.width*0.00208 /*4*/ : widthButton
        height: (pressedButton == true) ? heightButton - Screen.height*0.0037 /*4*/ : heightButton
        radius: radiusButton
        color: (pressedButton == true) ? enableColorButton : bgColorButton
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
                    visible: (sourceIcon == ""  || loading == true) ? false : true
                    width: sizeIcon
                    height: sizeIcon
                    anchors.verticalCenter: parent.verticalCenter
                    source: (pressedButton == true) ? sourceIconEnable : sourceIcon
                    property color colorIcon: colorTextButton
                    ColorOverlay {
                        anchors.fill: iconButton
                        source: iconButton
                        color: "white"
                    }
                }
                Text {
                    id: txtButton
                    visible: (textButton == "") ? false : true
                    anchors.verticalCenter: parent.verticalCenter
                    text: (pressedButton) ? textEnableButton : textButton
                    color: colorTextButton
                    font.pointSize: fontPointSize
                }
            }
        }

        MouseArea{
            id: idMousearea
            visible: if(disableButton == true || loading == true){ false }
                     else { true }
            propagateComposedEvents: true
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: {
                if(pressedButton == false){
                    bgButton.color = hoverColorBgButton
                    iconButton.colorIcon = hoverColorTextButton
                    txtButton.color = hoverColorTextButton
                    bgButton.border.color = hoverColorBorderButton
                }
                if(pressedButton == true){
                    bgButton.color = enableHoverColorBgButton
                    iconButton.colorIcon = hoverColorTextButton
                    txtButton.color = hoverColorTextButton
                    bgButton.border.color = hoverColorBorderButton
                }
            }
            onExited: {
                if(pressedButton == false){
                    bgButton.color = bgColorButton
                    iconButton.colorIcon = colorTextButton
                    txtButton.color = colorTextButton
                    bgButton.border.color = borderColorButton
                }
                if(pressedButton == true){
                    bgButton.color = enableColorButton
                    iconButton.colorIcon = colorTextButton
                    txtButton.color = colorTextButton
                    bgButton.border.color = borderColorButton
                }
            }

            onClicked: {
                pressedButton = !pressedButton
                btnClicked()
            }
        }
    }
    Keys.onPressed: if (event.key === Qt.Key_Return) { btnClicked() }
}
