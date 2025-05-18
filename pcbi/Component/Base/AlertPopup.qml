import QtQuick 2.0
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.3
import QtQuick.Window 2.3
import "qrc:/"

Popup{

    property string textAlert
    property int widthAlert
    property int heightAlert
    property string textOk:"باشه"
    property string textDots
    property bool textDotsVisible:false
    signal okBtnClicked()

    closePolicy: Popup.CloseOnEscape

    id: item
    modal: true
    focus: true
    width: idTextAlert.width + Screen.width*0.025 //48

    x: Screen.width*0.15625 /*300*/; y: -Screen.height*0.4629  /*-500*/

    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }

    Rectangle{
        id: bgPopup
        anchors.fill: parent
        color: "transparent"

        Column{
            anchors.fill: parent
            Rectangle{
                width: parent.width
                height: parent.height/2
                color: "transparent"

                Text {
                    id: idTextAlert
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top; anchors.topMargin: Screen.height*0.0111 //12
                    text: textAlert
                    font.pointSize: Screen.width*0.00625 //12
                    color: MyStyle.colorText
                }
                Text {
                    id: progressdots
                    anchors.top: parent.top; anchors.topMargin: Screen.height*0.0111 //12
                    anchors.right: idTextAlert.left
                    text: textDots
                    visible: textDotsVisible
                    font.pointSize: Screen.width*0.00625 //12
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width
                height: parent.height/2
                color: "transparent"
                MyButton{
                    id: btnOK
                    widthButton : (bgPopup.width-12)/2
                    heightButton : Screen.height*0.0444 //48
                    anchors.centerIn: parent
                    textButton : textOk
                    fontPointSize: Screen.width*0.00625 //12
                    borderColorButton: MyStyle.colorPrimary
                    widthBorderButton: Screen.width*0.00104 //2
                    hoverColorBorderButton : MyStyle.colorPrimary
                    onBtnClicked :{
                        item.close()
                        okBtnClicked()
                    }
                }
            }
        }
    }
}
