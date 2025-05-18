import QtQuick 2.9
import QtQuick.Window 2.12
import "qrc:/"
import "qrc:/Component/Combination"
import "qrc:/Component/Base"

Rectangle{
    width: parent.width - Screen.width*0.00833 //16
    height: parent.height - Screen.height*0.01481//16
    color: MyStyle.colorBackground
    radius: Screen.width*0.004166 //8
    anchors.centerIn: parent

    // RAM properties
    property real totalRam: 32
    property real usageRam: 0

    // STORAGE properties
    property real totalStorage: 8000
    property real usageStorage: 0

    // CPU properties

    property var device : DeviceHandler.getAllDevices()
    property int deviceCount
    property var cpus : [0,0,0,0,0,0,0,0]
    property var detailChart: DatabaseHandler.getCountOfLastWeekTokenImages()
    property var daysChart : ["شنبه", "یکشنبه", "دوشنبه", "سه‌شنبه", "چهارشنبه", "پنجشنبه" ]
    property var valuesChart : [1, 2, 3, 4, 5, 6]
    property var myArray

    Timer {
        interval: 10000
        running: true;
        repeat: true
        triggeredOnStart: true
        onTriggered:{
            SystemStat.update_stats()

            // set ram details
            var cpusss = new Array
            for( var i = 0 ; i<SystemStat.cpu_sensors() - 1 ; i++ ){
                cpusss[i] = parseInt((SystemStat.get_core_usage(2*i)+SystemStat.get_core_usage(2*i+1))/2)
            }
            cpus = cpusss

            totalRam = Math.round(SystemStat.get_total_ram()*100)/100
            usageRam = Math.round(SystemStat.get_ram_usage()*totalRam*100)/100

            // set cpu details
            // set storage details
            totalStorage = Math.round(SystemStat.get_fs_capacity("/")*100)/100
            usageStorage = Math.round(SystemStat.get_fs_usage("/") * totalStorage*100)/100
        }
    }

    Column{
        width: parent.width - Screen.width*0.01666 //32
        height: parent.height - Screen.height*0.02962 //32
        anchors.centerIn: parent
        spacing: Screen.height*0.01481 //16
        Row{
            layoutDirection: Qt.RightToLeft
            width: parent.width
            anchors.right: parent.right
            spacing: Screen.width*0.0083 //16
            Text {
                text: "مشخصات سیستم"
                color: MyStyle.colorText
                font.pointSize: Screen.width*0.0083 //16
                font.styleName: "Medium"
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        Row{
            width: parent.width
            anchors.right: parent.right
            spacing: Screen.width*0.0083 //16
            Row{
                id: valueRam
                spacing: Screen.width*0.00208 //4
                Text {
                    text: "RAM :"
                    color: MyStyle.colorText
                    font.pointSize: Screen.width*0.007291 //14
                    font.styleName: "Medium"
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: usageRam+"/"+totalRam
                    color: MyStyle.colorText
                    font.pointSize: Screen.width*0.00833 //16
                    font.styleName: "Bold"
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            Rectangle{
                width: parent.width - valueRam.width - Screen.width*0.01666 //32
                height: Screen.height*0.00925 //10
                radius: Screen.width*0.0026 //5
                color: MyStyle.colorBackground1
                anchors.verticalCenter: valueRam.verticalCenter
                Rectangle{
                    width: parent.width*(usageRam/totalRam)
                    height: Screen.height*0.00925 //10
                    radius: Screen.width*0.0026 //5
                    color: MyStyle.colorPrimary
                    Behavior on width {
                        NumberAnimation { duration: Screen.width*0.52 /*1000*/ }
                    }
                }
            }
        }
        Row{
            width: parent.width
            anchors.right: parent.right
            spacing: Screen.width*0.0083 //16
            Row{
                id: valueStorage
                spacing: Screen.width*0.00208 //4
                Text {
                    text: "Storage :"
                    color: MyStyle.colorText
                    font.pointSize: Screen.width*0.00729 //14
                    font.styleName: "Medium"
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: usageStorage+"/"+totalStorage
                    color: MyStyle.colorText
                    font.pointSize: Screen.width*0.00833 //16
                    font.styleName: "Bold"
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            Rectangle{
                width: parent.width - valueStorage.width - Screen.width*0.01666 //32
                height: Screen.height*0.00925 //10
                radius: Screen.width*0.0026 //5
                color: MyStyle.colorBackground1
                anchors.verticalCenter: valueStorage.verticalCenter
                Rectangle{
                    width: parent.width*(usageStorage/totalStorage)
                    height: Screen.height*0.00925 //10
                    radius: Screen.width*0.0026 //5
                    color: MyStyle.colorPrimary
                    Behavior on width {
                        NumberAnimation { duration: Screen.width*0.52 /*1000*/}
                    }
                }
            }
        }
        Row{
            width: parent.width
            anchors.right: parent.right
            spacing: Screen.width*0.0083 //16
            Text {
                id: valueCpu
                text: "CPU :"
                color: MyStyle.colorText
                font.pointSize: Screen.width*0.00729 //14
                font.styleName: "Medium"
                anchors.verticalCenter: parent.verticalCenter
            }

            Repeater {
                id: repeaterCpus
                model: SystemStat.cpu_sensors() - 1
                CircularProgressBar {
                    lineWidth: Screen.width*0.0052 //10
                    value: parseFloat(cpus[index]/100)
                    size: Screen.width*0.04166 //80
                    bgColor: "#e0e0e0"
                    barColor: MyStyle.colorPrimary

                    Text {
                        text: cpus[index] + "%"
                        anchors.centerIn: parent
                        font.pointSize: Screen.width*0.00625 //12
                        font.styleName: "Medium"
                        color: MyStyle.colorText
                    }
                }
            }
        }
    }
}
