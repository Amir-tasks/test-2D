import QtQuick 2.9
import QtQuick.Window 2.15
import QtQuick.Controls 2.12
import "qrc:/Component/Base"
import "qrc:/"

Popup {
    id: item
    width: Screen.width*1/4
    height: idColumn.height+2*item.padding
    modal: true
    focus: true
    anchors.centerIn: parent
    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }

    signal btnBackClicked

    Rectangle{
        id: bgPopup
        anchors.fill: parent
        width: parent.width
        height: parent.width
        color: "transparent"

        Column{
            id: idColumn
            width: parent.width
            spacing: Screen.height*0.0111 //12

            Row{
                width: parent.width
                layoutDirection: Qt.RightToLeft
                spacing: Screen.width*0.00625 //12
                MyButton{
                    widthButton: parent.height
                    heightButton: parent.height
                    anchors.verticalCenter: parent.verticalCenter
                    sourceIcon: "qrc:/icons/back.svg"
                    onBtnClicked: {
                        item.close()
                    }
                }
                Text{
                    text: "تنظیمات عکسبرداری"
                    color: MyStyle.colorText
                    anchors.verticalCenter: parent.verticalCenter
                    font.pointSize: Screen.width*0.00833 //16
                    font.styleName: "Medium"
                }
            }
            Rectangle{//Divider
                width: parent.width
                height: 1 + Screen.height*0.000925 //1
                color: MyStyle.colorPrimary
            }
            Row{
                width: parent.width
                layoutDirection: Qt.RightToLeft
                spacing: Screen.width*0.004166 //8
                Rectangle{
                    width: Screen.width*0.0625 //120
                    height: Screen.height*0.0333 //36
                    color: "transparent"
                    Text {
                        text: "محدوده X :"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors{
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                        }
                    }
                    Text {
                        text: "از"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors{
                            left: parent.left
                            verticalCenter: parent.verticalCenter
                        }
                    }
                }
                MyTextField{
                    id: idLimitStartX
                    width: Screen.width*0.05 //96
                    height: Screen.height*0.0333 //36
                    anchors.verticalCenter: parent.verticalCenter
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                }
                Text {
                    text: "   تا  "
                    font.pointSize: Screen.width*0.00625 //12
                    color: MyStyle.colorText
                    anchors.verticalCenter: parent.verticalCenter
                }
                MyTextField{
                    id: idLimitEndX
                    width: Screen.width*0.05 //96
                    height: Screen.height*0.0333 //36
                    anchors.verticalCenter: parent.verticalCenter
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                }
            }
            Row{
                width: parent.width
                layoutDirection: Qt.RightToLeft
                spacing: Screen.width*0.004166 //8
                Rectangle{
                    width: Screen.width*0.0625 //120
                    height: Screen.height*0.0333 //36
                    color: "transparent"
                    Text {
                        text: "محدوده Y :"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors{
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                        }
                    }
                    Text {
                        text: "از"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors{
                            left: parent.left
                            verticalCenter: parent.verticalCenter
                        }
                    }
                }
                MyTextField{
                    id: idLimitStartY
                    width: Screen.width*0.05 //96
                    height: Screen.height*0.0333 //36
                    anchors.verticalCenter: parent.verticalCenter
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                }
                Text {
                    text: "   تا  "
                    font.pointSize: Screen.width*0.00625 //12
                    color: MyStyle.colorText
                    anchors.verticalCenter: parent.verticalCenter
                }
                MyTextField{
                    id: idLimitEndY
                    width: Screen.width*0.05 //96
                    height: Screen.height*0.0333 //36
                    anchors.verticalCenter: parent.verticalCenter
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                }
            }
            Row{
                width: parent.width
                layoutDirection: Qt.RightToLeft
                spacing: Screen.width*0.004166 //8
                Rectangle{
                    width: Screen.width*0.0625 //120
                    height: Screen.height*0.0333 //36
                    color: "transparent"
                    Text {
                        text: "محدوده ولتاژ :"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors{
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                        }
                    }
                    Text {
                        text: "از"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors{
                            left: parent.left
                            verticalCenter: parent.verticalCenter
                        }
                    }
                }
                MyTextField{
                    id: idLimitStartVoltage
                    width: Screen.width*0.05 //96
                    height: Screen.height*0.0333 //36
                    anchors.verticalCenter: parent.verticalCenter
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                }
                Text {
                    text: "   تا  "
                    font.pointSize: Screen.width*0.00625 //12
                    color: MyStyle.colorText
                    anchors.verticalCenter: parent.verticalCenter
                }
                MyTextField{
                    id: idLimitEndVoltage
                    width: Screen.width*0.05 //96
                    height: Screen.height*0.0333 //36
                    anchors.verticalCenter: parent.verticalCenter
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                }
            }
            Row{
                width: parent.width
                layoutDirection: Qt.RightToLeft
                spacing: Screen.width*0.004166 //8
                Rectangle{
                    width: Screen.width*0.0625 //120
                    height: Screen.height*0.0333 //36
                    color: "transparent"
                    Text {
                        text: "محدوده جریان :"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors{
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                        }
                    }
                    Text {
                        text: "از"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors{
                            left: parent.left
                            verticalCenter: parent.verticalCenter
                        }
                    }
                }
                MyTextField{
                    id: idLimitStartCurrent
                    width: Screen.width*0.05 //96
                    height: Screen.height*0.0333 //36
                    anchors.verticalCenter: parent.verticalCenter
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                }
                Text {
                    text: "   تا  "
                    font.pointSize: Screen.width*0.00625 //12
                    color: MyStyle.colorText
                    anchors.verticalCenter: parent.verticalCenter
                }
                MyTextField{
                    id: idLimitEndCurrent
                    width: Screen.width*0.05 //96
                    height: Screen.height*0.0333 //36
                    anchors.verticalCenter: parent.verticalCenter
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                }
            }
            Row{
                width: parent.width
                layoutDirection: Qt.RightToLeft
                spacing: Screen.width*0.004166 //8
                Rectangle{
                    width: Screen.width*0.0625 //120
                    height: Screen.height*0.0333 //36
                    color: "transparent"
                    Text {
                        text: "اندازه میز :"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors{
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                        }
                    }
                    Text {
                        text: "طول"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors{
                            left: parent.left
                            verticalCenter: parent.verticalCenter
                        }
                    }
                }
                MyTextField{
                    id: idTableLength
                    width: Screen.width*0.05 //96
                    height: Screen.height*0.0333 //36
                    anchors.verticalCenter: parent.verticalCenter
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                }
                Text {
                    text: "عرض"
                    font.pointSize: Screen.width*0.00625 //12
                    color: MyStyle.colorText
                    anchors.verticalCenter: parent.verticalCenter
                }
                MyTextField{
                    id: idTableWidth
                    width: Screen.width*0.05 //96
                    height: Screen.height*0.0333 //36
                    anchors.verticalCenter: parent.verticalCenter
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                }
            }
            MyButton{
                widthButton: parent.width
                heightButton: Screen.height*0.0444 //48
                textButton : "ثبت"
                anchors.right: parent.right
                onBtnClicked: {
                }
            }
        }
    }
}



