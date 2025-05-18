import QtQuick 2.9
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.3
import QtQuick.Window 2.3
import "qrc:/"

Popup{

    property string textAlert
    property string textYes:"بله"
    property string textNo: "خیر"
    property int widthAlert
    property int heightAlert

    signal okBtnClicked()
    signal cancelBtnClicked()

    id: popupDeleteImage
    modal: true
    focus: true
    width: idTextAlert.width + Screen.width*0.025 //48
    height: Screen.height/2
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
            }

            Rectangle{
                width: parent.width
                height: parent.height/2
                color: "transparent"
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.bottom: parent.bottom
                    spacing: Screen.width*0.00625 //12
                    MyButton{
                        id: btnOK
                        widthButton : (bgPopup.width - Screen.width*0.00625 /*12*/)/2
                        heightButton : Screen.height*0.0444 //48
                        textButton : textYes
                        fontPointSize: Screen.width*0.00625 //12
                        borderColorButton: MyStyle.colorPrimary
                        widthBorderButton: Screen.width*0.00104 //2
                        hoverColorBorderButton : MyStyle.colorPrimary
                        onBtnClicked :{
                            okBtnClicked()
                        }
                    }
                    MyButtonSecondary{
                        id: btnCancel
                        widthButton : (bgPopup.width - Screen.width*0.00625 /*12*/)/2
                        heightButton : Screen.height*0.0444 //48
                        textButton : textNo
                        fontPointSize: Screen.width*0.00625 //12
                        widthBorderButton: Screen.width*0.00104 //2
                        colorTextButton: MyStyle.colorErorr
                        borderColorButton: MyStyle.colorErorr
                        hoverColorBorderButton : MyStyle.colorErorrLight
                        hoverColorTextButton: MyStyle.colorErorrLight
                        onBtnClicked :{
                            popupDeleteImage.close()
                            cancelBtnClicked()
                        }
                    }
                }
            }
        }
    }
}
