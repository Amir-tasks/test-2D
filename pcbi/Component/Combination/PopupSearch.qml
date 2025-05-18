import QtQuick 2.9
import QtQuick.Window 2.15
import QtQuick.Controls 2.12
import "qrc:/Component/Base"
import "qrc:/"

Popup {
    id: item
    width: Screen.width*1/2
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
                height: Screen.height*0.0333 //36
                layoutDirection: Qt.RightToLeft
                spacing: Screen.width*0.00625 //12
                MyButton{
                    widthButton: parent.height
                    heightButton: parent.height
                    anchors.verticalCenter: parent.verticalCenter
                    sourceIcon: "qrc:/icons/back.svg"
                    onBtnClicked: {
                        idResultColumn.visible = false
                        item.close()
                    }
                }
                Text{
                    text: "جست‌وجو"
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
                spacing: Screen.width*0.00625 //12
                MyTextField{
                    id: idInputSerach
                    width: parent.width-Screen.width*0.06875 //132
                }
                MyButton{
                    widthButton: Screen.width*0.0625 //120
                    heightButton: Screen.height*0.0444 //48
                    textButton : "جست‌وجو"
                    onBtnClicked: {
                        idResultColumn.visible = true
                    }
                }
            }
            Column{
                id: idResultColumn
                visible: false
                width: parent.width
                spacing: Screen.height*0.0111 //12
                Row{
                    width: parent.width
                    layoutDirection: Qt.RightToLeft
                    spacing: Screen.width*0.00208 //4
                    Text{
                        text: "۵ مورد در پروژه‌ها پیدا شد."
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                        font.styleName: "Medium"
                    }
                    MyButtonSecondary{
                        heightButton : Screen.height*0.02222 //24
                        widthButton: Screen.width*0.04166 /*80*/
                        direction: "LTR"
                        sizeIcon: Screen.width*0.01041 //20
                        sourceIcon: "qrc:/icons/left.svg"
                        textButton : "مشاهده"
                        fontPointSize: Screen.width*0.0052 //10
                        widthBorderButton: Screen.width*0.00104 //2
                        colorTextButton: MyStyle.colorPrimary
                        borderColorButton: "transparent"
                        hoverColorBorderButton : "transparent"
                        hoverColorTextButton: MyStyle.colorPrimaryLight
                        onBtnClicked :{
                        }
                    }
                }
                Row{
                    width: parent.width
                    layoutDirection: Qt.RightToLeft
                    spacing: Screen.width*0.00208 //4
                    Text{
                        text: "۵ مورد در مشتری‌ها پیدا شد."
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                        font.styleName: "Medium"
                    }
                    MyButtonSecondary{
                        heightButton : Screen.height*0.02222 //24
                        widthButton: Screen.width*0.04166 /*80*/
                        direction: "LTR"
                        sizeIcon: Screen.width*0.01041 //20
                        sourceIcon: "qrc:/icons/left.svg"
                        textButton : "مشاهده"
                        fontPointSize: Screen.width*0.0052 //10
                        widthBorderButton: Screen.width*0.00104 //2
                        colorTextButton: MyStyle.colorPrimary
                        borderColorButton: "transparent"
                        hoverColorBorderButton : "transparent"
                        hoverColorTextButton: MyStyle.colorPrimaryLight
                        onBtnClicked :{
                        }
                    }
                }
            }
        }
    }
}



