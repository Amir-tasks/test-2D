import QtQuick 2.9
import QtQuick.Controls 2.5
import QtQuick.Window 2.3

import "qrc:/"

Popup{
    id: item
    modal: true
    focus: true
    width: Screen.width/2
    height: contentColumn.height+padding*2
    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }

    property int currentMotorX: 0
    property int minMotorX: 0
    property int maxMotorX: 0

    property int currentMotorY: 0
    property int minMotorY: 0
    property int maxMotorY: 0

    property int currentMotorZ: 0
    property int minMotorZ: 0
    property int maxMotorZ: 0

    property int currentMotorDZ: 0
    property int minMotorDZ: 0
    property int maxMotorDZ: 0

    property int currentMotorT: 0
    property int minMotorT: 0
    property int maxMotorT: 0

    property int currentMotorS: 0
    property int minMotorS: 0
    property int maxMotorS: 0

    property var statesValues: []

    function updateList() {
        var states = CCUHandler.getStates()

        statesValues = []

        for(var s in states){
            let data = JSON.parse(states[s]);
            statesValues.push(data)
        }
        item.statesValues= statesValues
    }

    Timer {
        id : ccuStatusTimer
        interval: 1000
        running: true;
        repeat: true
        triggeredOnStart: true
        onTriggered:{
            updateList()
        }
    }

    Component.onCompleted: {
        updateList()
    }

    Column{
        id: contentColumn
        width: parent.width
        spacing: Screen.height*0.007407 //8

        Row{
            height: Screen.height*0.0444 //48
            width: parent.width
            spacing: Screen.width*0.00625 //12
            layoutDirection: Qt.RightToLeft

            MyButton{
                id :bgBack
                widthButton: parent.height - Screen.height*0.0037 //4
                heightButton: parent.height - Screen.height*0.0037 //4
                sourceIcon : "qrc:/icons/back.svg"
                onBtnClicked: item.close()
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: "نمایش وضعیت موتور"
                font.pointSize: Screen.width*0.0083 //16
                font.styleName: "Medium"
                color: MyStyle.colorText
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Row{
            height: Screen.height*0.0222 //24
            width: parent.width
            Text {
                width: (parent.width-parent.padding)/2
                height: parent.height
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "Statuses"
                color: MyStyle.colorText
                font.styleName: "Medium"
            }
            Rectangle{//Divider
                width: Screen.width*0.00052 + 1 //1
                height: Screen.height*0.01851 // 20
                anchors.verticalCenter: parent.verticalCenter
                color: MyStyle.colorText
            }
            Text {
                width: (parent.width-parent.padding)/2
                height: parent.height
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "Information(Limitation)"
                color: MyStyle.colorText
                font.styleName: "Medium"
            }
        }

        Rectangle{
            width: parent.width - Screen.width*0.0125 //24
            height: Screen.height*0.00092 + 1 //1
            anchors.horizontalCenter: parent.horizontalCenter
            color: MyStyle.colorText
        }


        Row{
            width: parent.width

            Column {
                width: parent.width
                spacing: Screen.height*0.0074 //8
                Row{
                    height: textStateXMin.height
                    width: parent.width
                    visible: (maxMotorX== 0) ? false : true
                    Text {
                        width: parent.width/4
                        height: textStateXMin.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: "Motor X : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/4
                        height: textStateXMin.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: currentMotorX
                        color: MyStyle.colorText
                    }

                    Text {
                        id: textStateXMin
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : "Minimum : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : minMotorX
                        color: MyStyle.colorText
                    }
                    Text {
                        id: textStateXMax
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : "Maximum : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : maxMotorX
                        color: MyStyle.colorText
                    }
                }

                Row{
                    height: textStateYMin.height
                    width: parent.width
                    visible: (maxMotorY== 0) ? false : true
                    Text {
                        width: parent.width/4
                        height: textStateYMin.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: "Motor Y‌ : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/4
                        height: textStateYMin.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text:  currentMotorY
                        color: MyStyle.colorText
                    }
                    Text {
                        id : textStateYMin
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : "Minimum : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : minMotorY
                        color: MyStyle.colorText
                    }
                    Text {
                        id: textStateYMax
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : "Maximum : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : maxMotorY
                        color: MyStyle.colorText
                    }
                }

                Row{
                    height: textStateZMin.height
                    width: parent.width
                    visible: (maxMotorZ== 0) ? false : true
                    Text {
                        width: parent.width/4
                        height: textStateZMin.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: "Motor Z : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/4
                        height: textStateZMin.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: currentMotorZ
                        color: MyStyle.colorText
                    }
                    Text {
                        id: textStateZMin
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : "Minimum : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text :  minMotorZ
                        color: MyStyle.colorText
                    }
                    Text {
                        id: textStateZMax
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : "Maximum : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : maxMotorZ
                        color: MyStyle.colorText
                    }
                }

                Row{
                    height: textStateDZMin.height
                    width: parent.width
                    visible: (maxMotorDZ== 0) ? false : true
                    Text {
                        width: parent.width/4
                        height: textStateDZMin.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: "Motor DZ : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/4
                        height: textStateDZMin.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: currentMotorDZ
                        color: MyStyle.colorText
                    }
                    Text {
                        id: textStateDZMin
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : "Minimum : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : minMotorDZ
                        color: MyStyle.colorText
                    }
                    Text {
                        id: textStateDZMax
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : "Maximum : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : maxMotorDZ
                        color: MyStyle.colorText
                    }
                }


                Row{
                    height: textStateTMin.height
                    width: parent.width
                    visible: (maxMotorT== 0) ? false : true
                    Text {
                        width: parent.width/4
                        height: textStateTMin.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: "Motor T : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/4
                        height: textStateTMin.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: currentMotorT
                        color: MyStyle.colorText
                    }
                    Text {
                        id: textStateTMin
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : "Minimum : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : minMotorT
                        color: MyStyle.colorText
                    }
                    Text {
                        id: textStateTMax
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : "Maximum : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : maxMotorT
                        color: MyStyle.colorText
                    }
                }

                Row{
                    height: textStateSMin.height
                    width: parent.width
                    visible: (maxMotorS== 0) ? false : true
                    Text {
                        width: parent.width/4
                        height: textStateSMin.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: "Motor S : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/4
                        height: textStateSMin.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text:  currentMotorS
                        color: MyStyle.colorText
                    }
                    Text {
                        id: textStateSMin
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : "Minimum : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : minMotorS
                        color: MyStyle.colorText
                    }
                    Text {
                        id: textStateSMax
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text : "Maximum : "
                        color: MyStyle.colorText
                    }
                    Text {
                        width: parent.width/8
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Screen.width*0.00833 //16
                        text :  maxMotorS
                        color: MyStyle.colorText
                    }
                }
            }
        }
    }
}
