import QtQuick 2.9
import QtQuick.Controls 2.5
import QtQuick.Window 2.3
import "qrc:/"
import "qrc:/Component/Combination"

Popup {
    id: popupAlert
    modal: true
    focus: true
    anchors.centerIn: parent
    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }

    function initiallize() {
        imageViewer.fitToScreen()
    }

    property string sourceImage
    property string titlePopup : "عنوان عکس"

   

    Rectangle{
        id: bgPopup
        anchors.fill: parent
        color: "transparent"

        Column{
            anchors.fill: parent
            spacing: Screen.height*0.0074 //8

            Rectangle{
                id: bgTop
                width: parent.width
                height: Screen.height*0.04814 //52
                color: "transparent"

                Text {
                    anchors{
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    text: title
                    font.pointSize: Screen.width*0.007291 //14
                    color: MyStyle.colorText
                }

                MyButton{
                    widthButton: Screen.width*0.01875 //36
                    heightButton: Screen.height*0.0333 //36
                    anchors{
                        left: parent.left
                        verticalCenter: parent.verticalCenter
                    }
                    sourceIcon: "\ue5cd"
                    fontPointSize: Screen.width*0.00625 //12
                    bgColorButton : MyStyle.colorPrimary
                    hoverColorBgButton : MyStyle.colorPrimaryLight
                    onBtnClicked: popupAlert.close()
                }

            }

            Rectangle{//Divider
                width: parent.width
                height: Screen.height*0.000925 + 1 //1
                color: MyStyle.colorPrimaryLight
                opacity: 0.2
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Rectangle{
                id: bgImage
                width: parent.width
                height: parent.height - Screen.height*0.06296 //52 - 8 - 8
                color: "transparent"
                ImageViewer{
                    id: imageViewer
                    anchors.fill: parent
                    imagesource: sourceImage

                }
            }
        }
    }
}
