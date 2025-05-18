import QtQuick 2.9
import QtQuick.Controls 2.5
import QtQuick.Window 2.3

import "qrc:/"

Popup{
    id: item
    modal: true
    focus: true
    width: Screen.width/2.5
    height: contentColumn.height+padding*2
//    anchors.centerIn: parent
    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }
    property var reverseColor: [1, 0, 1, 1, 0, 0, 1, 1, 0, 1, 1, 1, 1 ,0 ,0]
    property var valueStatuses
    property var valueErorrs
    property var titleStatuses: [
        "SW_Flmnt_ON_Lgal : ",
        "SW_Flmnt_ON : ",
        "SW_Flmnt_StndBy : ",
        "SW_HV_ON_Lgal : ",
        "SW_HV_ON : ",
        "SW_XRay : ",
        "SW_HV_Reg_OK : ",
        "SW_CR_Reg_OK : ",
        "SW_eeprom_erase : ",
        "SW_Audio_Alarm : ",
        "SW_Mos_Fan_ON : ",
        "SW_Tube_Fan_ON : ",
        "SW_WiFi_ON : ",
        "SW_LeakCheck : ",
        "SW_Warmup : "
    ]
    property var titleErorrs: [
        "SW_Interlock_Open : ",
        "SW_Interlock_Opened : ",
        "SW_Seasoning_ND : ",
        "SW_Maintanance : ",
        "SW_Tube_Leakage : ",
        "SW_CR_Fdback_Err : ",
        "SW_HV_Fdback_Err : ",
        "SW_Commnication : ",
        "SW_CR_CrtclOvr : ",
        "SW_CR_Overshoot : ",
        "SW_HV_CrtclOvr : ",
        "SW_HV_Overshoot : ",
        "SW_CrtclAsymtry : ",
        "SW_Asymmetry : ",
        "SW_Tube_Temp : ",
        "SW_Mos_Temp : ",
        "SW_Tube_Connect : ",
        "SW_Arcing : ",
        "SW_AC_Error : ",
        "SW_Supply_Error : ",
        "SW_Memory_Error : "
    ]

    function updateList(){
        let statusValues = JSON.parse(GCUHandler.getStatus());
        let erorrValues = JSON.parse(GCUHandler.getError());
        let valuesStatus= [
                (statusValues.SW_Flmnt_ON_Lgal),
                (statusValues.SW_Flmnt_ON),
                (statusValues.SW_Flmnt_StndBy),
                (statusValues.SW_HV_ON_Lgal),
                (statusValues.SW_HV_ON),
                (statusValues.SW_XRay),
                (statusValues.SW_HV_Reg_OK),
                (statusValues.SW_CR_Reg_OK),
                (statusValues.SW_eeprom_erase),
                (statusValues.SW_Audio_Alarm),
                (statusValues.SW_Mos_Fan_ON),
                (statusValues.SW_Tube_Fan_ON),
                (statusValues.SW_WiFi_ON),
                (statusValues.SW_LeakCheck),
                (statusValues.SW_Warmup),
            ]
        let valuesErorr= [
                (erorrValues.SW_Interlock_Open),
                (erorrValues.SW_Interlock_Opened),
                (erorrValues.SW_Seasoning_ND),
                (erorrValues.SW_Maintanance),
                (erorrValues.SW_Tube_Leakage),
                (erorrValues.SW_CR_Fdback_Err),
                (erorrValues.SW_HV_Fdback_Err),
                (erorrValues.SW_Commnication),
                (erorrValues.SW_CR_CrtclOvr),
                (erorrValues.SW_CR_Overshoot),
                (erorrValues.SW_HV_CrtclOvr),
                (erorrValues.SW_HV_Overshoot),
                (erorrValues.SW_CrtclAsymtry),
                (erorrValues.SW_Asymmetry),
                (erorrValues.SW_Tube_Temp),
                (erorrValues.SW_Mos_Temp),
                (erorrValues.SW_Tube_Connect),
                (erorrValues.SW_Arcing),
                (erorrValues.SW_AC_Error),
                (erorrValues.SW_Supply_Error),
                (erorrValues.SW_Memory_Error),
            ]
        item.valueStatuses = valuesStatus
        item.valueErorrs = valuesErorr
    }


    Timer{
        id : gcuLeakCheckTimer
        interval: 1000
        running: true;
        repeat: true
        triggeredOnStart: true
        onTriggered:{
            updateList()
        }
    }

    Column{
        id: contentColumn
        width: parent.width
        spacing: Screen.height*0.0074 //8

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
                font.pointSize: Screen.width*0.00833 //16
                font.styleName: "Medium"
                color: MyStyle.colorText
                anchors.verticalCenter: parent.verticalCenter
            }
        }


        Row{
            height: Screen.height*0.02222 //24
            width: parent.width
            Text {
                width: (parent.width-parent.padding)/2
                height: parent.height
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "statuses"
                color: MyStyle.colorText
                font.styleName: "Medium"
            }
            Rectangle{//Divider
                width: Screen.width*0.00052 + 1 //1
                height: Screen.height*0.01851 //20
                anchors.verticalCenter: parent.verticalCenter
                color: MyStyle.colorText
            }
            Text {
                width: (parent.width-parent.padding)/2
                height: parent.height
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "Erorrs"
                color: MyStyle.colorText
                font.styleName: "Medium"
            }
        }

        Rectangle{
            width: parent.width - Screen.width*0.0125 //24
            height: Screen.height*0.0009259 + 1 //1
            anchors.horizontalCenter: parent.horizontalCenter
            color: MyStyle.colorText
        }

        Row{
            width: parent.width

            Column {
                width: parent.width/2
                spacing: Screen.height*0.0074 //8
                Repeater {
                    model: 15
                    Rectangle{
                        height: Screen.height*0.029629 //32
                        width: parent.width
                        color: "transparent"
                        Text {
                            width: parent.width*2/3
                            height: Screen.height*0.029629//32
                            horizontalAlignment: Text.AlignLeft
                            verticalAlignment: Text.AlignVCenter
                            leftPadding: Screen.width*0.01041 //20
                            text: titleStatuses[index]
                            color: MyStyle.colorText
                        }
                        Rectangle {
                            width: parent.width/3
                            height: Screen.height*0.029629 //32
                            color: (valueStatuses && valueStatuses[index] ^ reverseColor[index]) ? MyStyle.colorErorr : MyStyle.colorInfo
                            anchors.right: parent.right
                            anchors.rightMargin: Screen.width*0.00625 // 12
                            Text {
                                anchors.fill: parent
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                text: (valueStatuses && valueStatuses[index] === true) ? "true" : false
                                color: MyStyle.colorText
                            }
                        }
                    }
                }
            }
            Column {
                width: parent.width/2
                spacing: Screen.height*0.0074 //8
                Repeater {
                    model: 21
                    Rectangle{
                        height: Screen.height*0.029629 //32
                        width: parent.width
                        color: "transparent"
                        Text {
                            height: Screen.height*0.029629 //32
                            horizontalAlignment: Text.AlignLeft
                            verticalAlignment: Text.AlignVCenter
                            leftPadding: Screen.width*0.008333 //16
                            text: titleErorrs[index]
                            color: MyStyle.colorText
                        }
                        Rectangle {
                            width: parent.width/3
                            height: Screen.height*0.029629 //32
                            color: (valueErorrs && valueErorrs[index]) ? MyStyle.colorErorr : MyStyle.colorInfo
                            anchors.right: parent.right
                            anchors.rightMargin: Screen.width*0.00625 // 12
                            Text {
                                anchors.fill: parent
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                text: (valueErorrs && valueErorrs[index]) ? "true" : "false"
                                color: MyStyle.colorText
                            }
                        }
                    }
                }
            }
        }
    }
}

