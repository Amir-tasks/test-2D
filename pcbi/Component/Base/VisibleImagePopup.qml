import QtQuick 2.9
import QtQuick.Controls 2.5
import QtQuick.Window 2.3
import "qrc:/"

Popup {
    id : visibelPopup
    modal: true
    focus: true

    signal deleteImage
    signal saveImage
    property string sourceImage: ""
    property string fileName: ""
    property int projectId: 0

    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }

    width: Screen.width/3 - Screen.height*0.02777 //30
    height: Screen.height/2


    Column{
        width: parent.width
        spacing: Screen.height*0.0074 //8

        Image {
            width: parent.width
            height: Screen.height/2 - Screen.width*0.04166 /*80*/
            id: visibleImage
            source: sourceImage
            fillMode: Image.PreserveAspectFit
        }

        Rectangle {
            height: 30
            width: parent.width
            color: "transparent"

            Row{
                anchors.bottom:  parent.bottom
                anchors.fill: parent
                Rectangle{
                    height: Screen.height*0.05925 //64
                    width: parent.width/4
                    color: "transparent"
                    anchors.right: parent.right

                    MyButton {
                        textButton: "ذخیره"
                        widthButton : parent.width
                        heightButton : 5*Screen.height*0.0074 //8 parent.height-Screen.height*0.01481 //16
                        fontPointSize: Screen.width*0.00729 //14
                        onBtnClicked: function() {
                            saveImage()
                        }
                    }
                }

                Rectangle{
                    height: Screen.height*0.05925 //64
                    width: parent.width/4
                    color: "transparent"
                    anchors.left: parent.left

                    MyButton {
                        textButton: "حذف"
                        widthButton : parent.width
                        heightButton : 5*Screen.height*0.0074 //8 parent.height-Screen.height*0.01481 //16
                        fontPointSize: Screen.width*0.00729 //14
                        onBtnClicked: function() {
                            deleteImage()
                        }
                    }
                }
            }
        }
    }
}
