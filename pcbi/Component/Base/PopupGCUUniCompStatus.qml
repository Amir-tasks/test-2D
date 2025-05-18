import QtQuick 2.9
import QtQuick.Controls 2.5
import QtQuick.Window 2.3

import "qrc:/"

Popup{
    id: item
    modal: true
    focus: true
    width: Screen.width/6
    height: contentColumn.height+padding*2

    property int status: 0
    property int voltagee: 0
    property int currentt: 0
    property var statesValues: []

    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }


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
                text: "نمایش وضعیت مولد"
                font.pointSize: Screen.width*0.0083 //16
                font.styleName: "Medium"
                color: MyStyle.colorText
                anchors.verticalCenter: parent.verticalCenter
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
                    height: textStateXMax.height
                    width: parent.width
                    visible: true
                    Text {
                        width: parent.width/4
                        height: textStateXMax.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: "Status : "
                        color: MyStyle.colorText
                    }

                    Rectangle {
                        width: 3*parent.width/4
                        height: textStateXMax.height
                        color: (status === 2) ? MyStyle.colorInfo : ((status === 3) ? MyStyle.colorInfo : MyStyle.colorErorr )

                        Text {
                            id: textStateXMax
                            width: parent.width/8
                            horizontalAlignment: Text.AlignLeft
                            verticalAlignment: Text.AlignVCenter
                            anchors.centerIn: parent
                            leftPadding: -Screen.width*0.00416 //16
                            text :((status === 2)?"Ready-XOFF" :
                                                   ((status === 3) ?"XON" :
                                                                    ((status === 8) ? "Error information" :
                                                                                        ((status === 0) ? "Need Warm Up" :
                                                                                                            ((status === 6) ?"Warming Up" :
                                                                                                                            ((status === 1)?"Pre Heat":
                                                                                                                                            ((status === 4)?"Over" :
                                                                                                                                                            ((status === 7)?"Arc" :
                                                                                                                                                                            ((status === 5)?"Inter Lock Off" :"No connection")))))))))
                            color: MyStyle.colorText
                        }
                    }
                }

                Row{
                    height: textStateYMin.height
                    width: parent.width
                    visible: true
                    Text {
                        width: parent.width/4
                        height: textStateYMin.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: "Voltage : "
                        color: MyStyle.colorText
                    }
                    Rectangle {
                        width: 3*parent.width/4
                        height: textStateXMax.height
                        color: (status === 2) ? MyStyle.colorInfo : ((status === 3) ? MyStyle.colorInfo : MyStyle.colorErorr )
                        Text {
                            id: textStateYMax
                            width: parent.width/8
                            horizontalAlignment: Text.AlignLeft
                            verticalAlignment: Text.AlignVCenter
                            anchors.centerIn: parent
                            leftPadding: -Screen.width*0.00416 //16
                            text : (status === 3) ? voltagee : "-"
                            color: MyStyle.colorText
                        }
                    }
                }

                Row{
                    height: textStateSZMin.height
                    width: parent.width
                    visible:true
                    Text {
                        width: parent.width/4
                        height: textStateSZMin.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: "Current : "
                        color: MyStyle.colorText
                    }
                    Rectangle {
                        width: 3*parent.width/4
                        height: textStateXMax.height
                        color: (status === 2) ? MyStyle.colorInfo : ((status === 3) ? MyStyle.colorInfo : MyStyle.colorErorr )
                        Text {
                            id: textStateSZMax
                            width: parent.width/8
                            horizontalAlignment: Text.AlignLeft
                            verticalAlignment: Text.AlignVCenter
                            anchors.centerIn: parent
                            leftPadding: -Screen.width*0.00416 //16
                            text : (status === 3) ? currentt : "-"
                            color: MyStyle.colorText
                        }
                    }
                }
            }
        }
    }
}
