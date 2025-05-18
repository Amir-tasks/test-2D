import QtQuick 2.9
import QtQuick.Controls 2.12
import QtQuick.Window 2.15
import "qrc:/"
import "qrc:/Component/Base"

Popup {
    id: item
    width: Screen.width*1/3
    height: Screen.height*5/6
    modal: true
    focus: true
    closePolicy : Popup.NoAutoClose
    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }

    property int counter: 0
    property var selectedBox: [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]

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
                Row{
                    width: parent.width/2
                    height: Screen.height*0.0333 //36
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
                        text: "نامگذاری خودکار"
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                        font.pointSize: Screen.width*0.00833 //16
                        font.styleName: "Medium"
                    }
                }
                Row{
                    width: parent.width/2
                    height: Screen.height*0.0333 //36
                    spacing: Screen.width*0.00625 //12
                    Switch{
                        anchors.verticalCenter: parent.verticalCenter
                    }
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
                Text {
                    width: Screen.width*0.08333 //160
                    text: "نام نما :"
                    font.pointSize: Screen.width*0.00625 //12
                    color: MyStyle.colorText
                    anchors.verticalCenter: parent.verticalCenter
                }
                MyTextField{
                    width: Screen.width*0.10833 //208
                    height: Screen.height*0.037 //40
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            Row{
                width: parent.width
                layoutDirection: Qt.RightToLeft
                spacing: Screen.width*0.004166 //8
                Text {
                    width: Screen.width*0.08333 //160
                    text: "نوع نما :"
                    font.pointSize: Screen.width*0.00625 //12
                    color: MyStyle.colorText
                    anchors.verticalCenter: parent.verticalCenter
                }
                MyComboBox{
                    height: Screen.height*0.037 //40
                    width: Screen.width*0.10833 //208
                    anchors.verticalCenter: parent.verticalCenter
                    textRole: "key"
                    valueRole: "value"
                    model: ListModel {
                        ListElement { key: "1"; value: 1 }
                        ListElement { key: "2"; value: 2 }
                    }
                }
            }
            Row{
                width: parent.width
                layoutDirection: Qt.RightToLeft
                spacing: Screen.width*0.004166 //8
                Text {
                    width: Screen.width*0.08333 //160
                    text: "تعداد سطر و ستون :"
                    font.pointSize: Screen.width*0.00625 //12
                    color: MyStyle.colorText
                    anchors.verticalCenter: parent.verticalCenter
                }
                MyComboBox{
                    id: comboboxRow
                    height: Screen.height*0.037 //40
                    width: Screen.width*0.05208 //100
                    anchors.verticalCenter: parent.verticalCenter
                    textRole: "key"
                    valueRole: "value"
                    model: ListModel {
                        ListElement { key: "1"; value: 1 }
                        ListElement { key: "2"; value: 2 }
                        ListElement { key: "3"; value: 3 }
                        ListElement { key: "4"; value: 4 }
                        ListElement { key: "5"; value: 5 }
                        ListElement { key: "6"; value: 6 }
                    }
                }
                MyComboBox{
                    id: comboboxColumn
                    height: Screen.height*0.037 //40
                    width: Screen.width*0.05208 //100
                    anchors.verticalCenter: parent.verticalCenter
                    textRole: "key"
                    valueRole: "value"
                    model: ListModel {
                        ListElement { key: "1"; value: 1 }
                        ListElement { key: "2"; value: 2 }
                        ListElement { key: "3"; value: 3 }
                        ListElement { key: "4"; value: 4 }
                        ListElement { key: "5"; value: 5 }
                        ListElement { key: "6"; value: 6 }
                    }
                }
            }
            Row{
                width: parent.width
                layoutDirection: Qt.RightToLeft
                spacing: Screen.width*0.004166 //8
                Text {
                    width: Screen.width*0.08333 //160
                    text: "متن اولیه :"
                    font.pointSize: Screen.width*0.00625 //12
                    color: MyStyle.colorText
                    anchors.verticalCenter: parent.verticalCenter
                }
                MyTextField{
                    width: Screen.width*0.10833 //208
                    height: Screen.height*0.037 //40
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            Rectangle{//Divider
                width: parent.width
                height: 1 + Screen.height*0.000925 //1
                color: MyStyle.colorBackground
            }
            Grid {
                id: idGrid
                columns: comboboxColumn.currentValue
                rows: comboboxRow.currentValue
                spacing: Screen.width*0.00104 //2
                anchors.horizontalCenter: parent.horizontalCenter
                Repeater{
                    id: idRepeater
                    model: comboboxRow.currentValue * comboboxColumn.currentValue
                    Rectangle {
                        color: selectedBox[index] ? MyStyle.colorPrimary : MyStyle.colorPrimaryLight
                        width: Screen.width*0.02604 //50
                        height: Screen.height*0.04629 //50
                        Text {
                            visible: selectedBox[index] ? true : false
                            text: selectedBox[index]
                            anchors.centerIn: parent
                        }
                        MouseArea{
                            anchors.fill: parent
                            onClicked: {
                                let selected = selectedBox
                                if(selectedBox[index] === 0){
                                    counter++
                                    selected[index] = counter
                                }
                                selectedBox = selected
                            }
                        }
                    }
                }
            }
            MyButton{
                widthButton: Screen.width*0.125 //240
                heightButton: Screen.height*0.0333 //36
                sourceIcon: "qrc:/icons/trash.svg"
                textButton : "پاک کردن همه"
                fontPointSize: Screen.width*0.00625 //12
                sizeIcon : Screen.width*0.01041 //20
                radiusButton : Screen.width*0.004166 //8
                anchors.horizontalCenter: parent.horizontalCenter
                onBtnClicked: {
                    counter= 0
                    selectedBox= [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
                }
            }
            Rectangle{//Divider
                width: parent.width
                height: 1 + Screen.height*0.000925 //1
                color: MyStyle.colorBackground
            }
            Column{
                width: parent.width
                Text{
                    text: "نماهای اضافه شده"
                    color: MyStyle.colorText
                    anchors.right: parent.right
                    font.pointSize: Screen.width*0.00625 //12
                    font.styleName: "Medium"
                }

            }
        }
    }
}
