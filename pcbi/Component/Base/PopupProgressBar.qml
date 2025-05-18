import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.12
import QtQuick.Controls.Material 2.3
import QtQuick.Layouts 1.3
import Qt.labs.folderlistmodel 2.15
import QtGraphicalEffects 1.15

import "qrc:/"

Popup{
    id : ownProgressBar
    anchors.centerIn: parent
    //    anchors.fill : parent.Center
    width: parent.width/6
    height: parent.height/8
    focus: true
    modal: true
    closePolicy: Popup.NoAutoClose
    Column{
        spacing: 10
        height: parent.height
        width: parent.width
        Row{
            height: parent.height /2
            width: parent.width
            //            anchors{left : parent
            //                right : parent
            ////                top:  parent.top
            //            }
            ProgressBar {
                padding: 2
                height: parent.height
                width:  parent.width
                anchors.centerIn: parent
                from :ArmanClass.getMinimom
                to: ArmanClass.getMaximom
                value: ArmanClass.getProgress

                background: Rectangle {
                    color: "black"
                }

                contentItem: Item {
                    Rectangle {
                        width: control.visualPosition * parent.width
                        height: parent.height
                        color: "green"
                    }
                }
            }
        }
        Row{
            spacing: 10
            width: parent.width
            height: parent.height/3
            //                        anchors.bottom: parent.Bottom
            //                        height: parent/2
            //                      width: parent
            //                        anchors{left : parent
            //                            right : parent
            //                            bottom:  parent.bottom}
            MyButton{
                widthButton : 64
                heightButton : 48
                textButton : "انصراف"
                onBtnClicked: {
                    ownProgressBar.close()
                }
            }
            MyButton{
                widthButton : 64
                heightButton : 48
                textButton : "شروع"
                onBtnClicked: {
                    ArmanClass.openQFileDialog()
                     PopupSelectDevice.open()

                }
            }
        }
    }
}
