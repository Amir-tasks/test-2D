import QtQuick 2.9
import QtQuick.Controls 2.5
import QtQuick.Window 2.3
import "qrc:/"

Popup{
    id: item

    property string textAlert
    property string titleHelp
    signal okBtnClicked()

    closePolicy: Popup.CloseOnEscape
    modal: true
    focus: true
    width: idTextAlert.width + Screen.width*0.01666 //32
    height: contentCol.height + Screen.height*0.02962 //32
    padding: Screen.width*0.00833 //16

    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }

    Column{
        id:contentCol
        width: parent.width
        spacing: Screen.height*0.0074 //8

        Row{
            width: parent.width
            height: Screen.height*0.02962 //32
            layoutDirection: Qt.RightToLeft
            spacing: Screen.width*0.00416 //8
            MyIcon {
                sourceIcon: "qrc:/icons/help-circle.svg"
                colorIcon: MyStyle.colorText
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: "راهنمای "+ titleHelp
                font.pointSize: Screen.width*0.00729 //14
                color: MyStyle.colorText
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Rectangle{//Divider
            width: parent.width
            height: Screen.height*0.000925 + 1 //1
            color: MyStyle.colorPrimaryLight
            opacity: 0.2
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Text {
            id: idTextAlert
            anchors.right: parent.right
            text: textAlert
            font.pointSize: Screen.width*0.00625 //12
            color: MyStyle.colorText
        }

        MyButton{
            id: btnOK
            widthButton : Screen.width*0.075 //48*3
            heightButton : Screen.height*0.0444  //48
            anchors.horizontalCenter: parent.horizontalCenter
            textButton : "باشه"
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
