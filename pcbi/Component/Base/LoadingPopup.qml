import QtQuick 2.9
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.3
import QtQuick.Window 2.15
import "qrc:/"
import "qrc:/Component/Base/"

Popup{

    property string textAlert : "لطفا صبر کنید..."
    property int widthAlert
    property int heightAlert
    property bool haveCancelButton: true
    property bool anchorsCenter: true
    signal cancelBtnClicked()

    closePolicy: Popup.NoAutoClose

    id: popupLoading
    modal: true
    focus: true
    width: idTextAlert.width + Screen.width*0.06666 //128
    height: contentColumn.height + Screen.height*0.02962 //32
    anchors.centerIn: (anchorsCenter) ? parent : ""
    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }
     padding: 0
    Column{
        id: contentColumn
        width: idTextAlert.width
        anchors.horizontalCenter: parent.horizontalCenter
        topPadding: Screen.height*0.02962 //32
        spacing: Screen.width*0.01666 //32

        Image {
            id: loadingImage
            source:
                if (MyStyle.colorStyle === "1" || MyStyle.colorStyle === "2") "qrc:/Images/loadingWhite.png"
                else if (MyStyle.colorStyle === "3" || MyStyle.colorStyle === "4") "qrc:/Images/loadingBlack.png"
            width: Screen.width*0.025 //48
            height: Screen.height*0.0444 //48
            anchors.horizontalCenter: parent.horizontalCenter
            NumberAnimation on rotation {
                from: 0; to: 360; running: loadingImage.visible == true;
                loops: Animation.Infinite; duration: 1500;
            }
        }

        Text {
            id: idTextAlert
            anchors.horizontalCenter: parent.horizontalCenter
            text: textAlert
            font.pointSize: Screen.width*0.007291 //14
            color: MyStyle.colorText
        }

        MyButton{
            widthButton: Screen.width*0.075 //144
            heightButton: Screen.height*0.0444 //48
            textButton : "لغو"
            fontPointSize : Screen.width*0.007291 //14
            anchors.horizontalCenter: parent.horizontalCenter
            onBtnClicked :{
                cancelBtnClicked()
            }
        }
    }
}
