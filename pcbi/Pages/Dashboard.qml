import QtQuick 2.9
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtCharts 2.3
import QtGraphicalEffects 1.15
import "qrc:/"
import "qrc:/Component/Combination"
import "qrc:/Component/Base"

Item {
    id:dashboardPage
    property var isvisible
    property int access
    readonly property int access_project_gallery: 18
    readonly property int access_project_imaging: 19
    signal btnResumeShootingClicked(int index)
    signal btnExportClicked()
    signal btnGalleryClicked(int projectId, var projectName)

    property var lastProjectDetail//: DatabaseHandler.lastProjectDetail().split("-")
    property var lastTimeUsed//: DatabaseHandler.intervallastCapturedImage().split("-")
    property string upTime: ""
    property string dateTime: ""
    property var detailChart//: DatabaseHandler.getCountOfLastWeekTokenImages()
    property var daysChart : ["شنبه", "یکشنبه", "دوشنبه", "سه‌شنبه", "چهارشنبه", "پنجشنبه" ]
    property var valuesChart : [1, 2, 3, 4, 5, 6]
    property var myArray
    property string help_file_path:"file:///usr/share/amf/pcbi/p10x/"+ArmanClass.getPname().toLowerCase()+"/dashboard.pdf"

Component.onCompleted:{
//    console.log("visible = "+visible)
    let lPD = DatabaseHandler.lastProjectDetail()
    if(lPD===-1){
        ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۱۴)")
        lPD = "0;NULL;0;0"
        }
    lastProjectDetail = lPD.split(";")
    let lTU = DatabaseHandler.intervallastCapturedImage()
    if(lTU===-1){
        ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۱۵)")
        lTU = "--"
        }
    lastTimeUsed = lTU.split("-")
    detailChart = DatabaseHandler.getCountOfLastWeekTokenImages()
    if(detailChart[0]===-1)
        ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۱۶)")
}

    function dayOfChart(){
        var days = new Array
        for(var i=0 ; i < detailChart.length ; i++){
            var numberDay = detailChart[i].split("-")[0];
            if ( numberDay === 0 ) days[i] = "یکشنبه"
            else if ( numberDay === 1 ) days[i] = "دوشنبه"
            else if ( numberDay === 2 ) days[i] = "سه‌شنبه"
            else if ( numberDay === 3 ) days[i] = "چهارشنبه"
            else if ( numberDay === 4 ) days[i] = "پنجشنبه"
            else if ( numberDay === 5 ) days[i] = "جمعه"
            else if ( numberDay === 6 ) days[i] = "شنبه"
        }
        return days
    }

    function valueOfDay(){
        var values = new Array
        for(var i=0 ; i < detailChart.length ; i++){
            values[i] = detailChart[i].split("-")[1];
        }
        return values
    }

    function cpuUsage(){
        var cpus = new Array
        for( var i = 0 ; i<SystemStat.cpu_sensors() - 1 ; i++ ){
            dashboardPage.cpus[i] = (SystemStat.get_core_usage(2*i)+SystemStat.get_core_usage(2*i+1))/2
        }
        return cpus
    }

    Timer {
        interval: 10000
        running: true;
        repeat: true
        triggeredOnStart: true
        onTriggered:{
            SystemStat.update_stats()
            var upTimeHours = `${SystemStat.get_uptime_hours()}`
            var upTimeMinutes = `${SystemStat.get_uptime_minutes()}`
            upTime = ( upTimeHours == 0 ) ? upTimeMinutes + " دقیقه" : (upTimeHours + " ساعت " + upTimeMinutes + " دقیقه")
            dateTime = `${SystemStat.get_systemtime_hours()}:${SystemStat.get_systemtime_minutes()}`
        }
    }


    Column{
        visible: dashboardPage.isvisible
        width: parent.width
        height: parent.height
        Row{
            layoutDirection: Qt.RightToLeft
            width: parent.width
            height: parent.height/4
            Rectangle{
                width: parent.width/3
                height: parent.height
                color: "transparent"
                Rectangle{
                    width: parent.width - Screen.width*0.0083 //-16
                    height: parent.height - Screen.height*0.01481 //-16
                    color: MyStyle.colorBackground
                    radius: Screen.width*0.0041 //8
                    anchors.centerIn: parent
                    Column{
                        anchors.centerIn: parent
                        height:  Screen.height*0.09259 //100
                        spacing: Screen.height*0.01851 //20
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "تعداد عکس‌های گرفته شده"
                            color: MyStyle.colorText
                            font.pointSize: Screen.width*0.009375 //18
                            
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: getCountOfAllTakenImages()
                            color: MyStyle.colorText
                            font.pointSize: Screen.width*0.016666 //32
                            font.styleName: "Medium"
                            function getCountOfAllTakenImages(){
                                let n=DatabaseHandler.getCountOfAllTakenImages()
                                if(n===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۴)")
                                else return n
                            }
                        }
                    }
                }
            }

            Rectangle{
                width: parent.width/3
                height: parent.height
                color: "transparent"
                Rectangle{
                    width: parent.width - Screen.width*0.0083 //-16
                    height: parent.height - Screen.height*0.01481 //-16
                    color: MyStyle.colorBackground
                    radius: Screen.width*0.0041 //8
                    anchors.centerIn: parent
                    Column{
                        anchors.centerIn: parent
                        height: Screen.height*0.12962  //140
                        spacing: Screen.height*0.03333  //36
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "آخرین زمان عکسبرداری"
                            color: MyStyle.colorText
                            font.pointSize: Screen.width*0.009375 //18
                            
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text:
                                if(lastTimeUsed[2] ==="" && lastTimeUsed[1] === "" && lastTimeUsed[0] ==="") "نامشخص"
                                else if(lastTimeUsed[2] < 1 && lastTimeUsed[1] === 0 && lastTimeUsed[0] ===0) "لحظاتی پیش"
                                else if (lastTimeUsed[0] === "N") "تصویری موجودی نیست"
                                else if (lastTimeUsed[1] === 0&& lastTimeUsed[0] ===0) lastTimeUsed[2] + "دقیقه پیش"
                                else if (lastTimeUsed[2] === 0&& lastTimeUsed[0] ===0) lastTimeUsed[1] + "ساعت پیش"
                                else if ( lastTimeUsed[0] ===0) lastTimeUsed[1] + "ساعت و " + " " + lastTimeUsed[2] + "دقیقه پیش"
                                else lastTimeUsed[0] +"روز و "+lastTimeUsed[1] + "ساعت و" + " " + lastTimeUsed[2] + "دقیقه پیش"
                            color: MyStyle.colorText
                            font.pointSize: Screen.width*0.014583 //28
                            font.styleName: "Medium"
                        }
                    }
                }
            }

            Rectangle{
                width: parent.width/3
                height: parent.height
                color: "transparent"
                Rectangle{
                    width: parent.width - Screen.width*0.0083 //-16
                    height: parent.height - Screen.height*0.01481//-16
                    color: MyStyle.colorBackground
                    radius: Screen.width*0.004166 //8
                    anchors.centerIn: parent
                    MyIcon{
                        sourceIcon: "qrc:/icons/help-circle.svg"
                        colorIcon: MyStyle.colorPrimary
                        sizeIcon: Screen.width*0.017
                        anchors.left: parent.left
                        MouseArea{
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Qt.openUrlExternally(help_file_path)
                        }
                    }
                    Column{
                        width: parent.width/1.2
                        anchors.centerIn: parent
                        spacing: Screen.height*0.02222 //24


                        Row{
                            layoutDirection: Qt.RightToLeft
                            anchors.right: parent.right
                            spacing: Screen.width*0.00833 //16
                            Text {
                                text: "تعداد مشتری‌ها :"
                                color: MyStyle.colorText
                                font.pointSize: Screen.width*0.00937 //18
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: getCountOfCustomer()
                                color: MyStyle.colorText
                                font.pointSize: Screen.width*0.01458//28
                                font.styleName: "Medium"
                                anchors.verticalCenter: parent.verticalCenter

                                function getCountOfCustomer(){
                                    let n=DatabaseHandler.getCountOfCustomer()
                                    if(n===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۵)")
                                    else return n
                                }

                            }
                        }
                        Rectangle{ //Divider
                            id: divider
                            width: parent.width; height: Screen.height*0.000925 + 1 //1
                            color: MyStyle.colorNeutral
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        Row{
                            layoutDirection: Qt.RightToLeft
                            anchors.right: parent.right
                            spacing: Screen.width*0.00833 //16
                            Text {
                                text: "تعداد پروژه‌ها :"
                                color: MyStyle.colorText
                                font.pointSize: Screen.width*0.00937 //18
                                
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                color: MyStyle.colorText
                                text: getCountOfProject()
                                font.pointSize: Screen.width*0.01458 //28
                                font.styleName: "Medium"
                                anchors.verticalCenter: parent.verticalCenter

                                function getCountOfProject(){
                                    let n=DatabaseHandler.getCountOfProject()
                                    if(n===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۶)")
                                    else return n
                                }
                            }
                        }
                    }
                }
            }
        }

        Row{
            layoutDirection: Qt.RightToLeft
            width: parent.width
            height: parent.height*2/4

            Rectangle{
                width: parent.width/2
                height: parent.height
                color: "transparent"
                Rectangle{
                    width: parent.width - Screen.width*0.00833 //16
                    height: parent.height - Screen.height*0.01481 //16
                    color: MyStyle.colorBackground
                    radius: Screen.width*0.00416//8
                    anchors.centerIn: parent
                    Column{
                        anchors.fill: parent
                        spacing: Screen.height*0.0111 //12
                        topPadding: Screen.height*0.0222 //24
                        Text {
                            anchors.right: parent.right;
                            anchors.rightMargin: Screen.width*0.0125 //24
                            color: MyStyle.colorText
                            text: "تصاویر گرفته شده در هفته اخیر"
                            font.pointSize: Screen.width*0.00833 //16
                            
                        }

                        ChartView {
                            width: parent.width - Screen.width*0.05 /*-96*/; height: parent.height - Screen.height*0.0888//-96
                            anchors.horizontalCenter: parent.horizontalCenter
                            antialiasing: true
                            legend.visible: false
                            theme:
                                if (MyStyle.colorStyle === "1" || MyStyle.colorStyle === "2") ChartView.ChartThemeDark
                                else if (MyStyle.colorStyle === "3" || MyStyle.colorStyle === "4") ChartView.ChartThemeLight
                            BarSeries {
                                id: chartCompletedProfiles1
                                axisX: BarCategoryAxis { categories: dayOfChart() }
                                BarSet { values: valueOfDay() }
                            }
                        }
                    }
                }
            }

            Rectangle{
                width: parent.width/2
                height: parent.height
                color: "transparent"
                Rectangle{
                    width: parent.width - Screen.width*0.00833//-16
                    height: parent.height - Screen.height*0.01481 //16
                    color: MyStyle.colorBackground
                    radius: Screen.width*0.0041 //8
                    anchors.centerIn: parent
                    Column{
                        spacing: Screen.height*0.03333 //36
                        topPadding: Screen.height*0.03333 //36
                        anchors{
                            right: parent.right
                            rightMargin: Screen.width*0.01875 //36
                        }
                        Row{
                            layoutDirection: Qt.RightToLeft
                            anchors.right: parent.right
                            spacing: Screen.width*0.00833 //16
                            Text {
                                text: "آخرین پروژه انجام شده :"
                                color: MyStyle.colorText
                                font.pointSize: Screen.width*0.009375 //18
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: lastProjectDetail[1]
                                color: MyStyle.colorText
                                font.pointSize: Screen.width*0.0125 //24
                                font.styleName: "Medium"
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        Row{
                            layoutDirection: Qt.RightToLeft
                            anchors.right: parent.right
                            spacing: 16
                            Text {
                                text: "تعداد تصاویر گرفته شده :"
                                color: MyStyle.colorText
                                font.pointSize: Screen.width*0.009375 //18
                                
                                font.styleName: "Medium"
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: lastProjectDetail[2]
                                color: MyStyle.colorText
                                font.pointSize: Screen.width*0.0125 //24
                                font.styleName: "Medium"
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        Row{
                            layoutDirection: Qt.RightToLeft
                            anchors.right: parent.right
                            spacing: Screen.width*0.00833//16
                            Text {
                                text: "تعداد تصاویر ویرایش شده :"
                                color: MyStyle.colorText
                                font.pointSize: Screen.width*0.009375 //18
                                
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: lastProjectDetail[3]
                                color: MyStyle.colorText
                                font.pointSize: Screen.width*0.0125 //24
                                font.styleName: "Medium"
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                    }
                    Rectangle{
                        width: parent.width/1.2; height: Screen.height*0.1037 //112
                        anchors.bottom: parent.bottom
                        color: "transparent"
                        Row{
                            layoutDirection: Qt.RightToLeft
                            leftPadding: Screen.width*0.0125 //24
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Screen.width*0.00833 //16
                            MyButton{
                                id: btnLastProjectContinue
                                widthButton: Screen.width*0.125 //240
                                heightButton: Screen.height*0.05925 //64
                                fontPointSize : Screen.width*0.007291 //14
                                sizeIcon: Screen.width*0.01458 //28
                                sourceIcon: "qrc:/icons/camera.svg"
                                textButton: "ادامه به عکسبرداری"
                                disableButton:((access>>access_project_imaging)%2)?0:1
                                onBtnClicked: {
                                    CCUHandler.cState()
                                    GCUHandler.cState()
                                    if(lastProjectDetail[1]==="NULL") ArmanClass.notify("Error","پروژه ای وجود ندارد!")
                                    else btnResumeShootingClicked(parseInt(lastProjectDetail[0]))
                                }
                            }
                            MyButton{
                                widthButton: Screen.width*0.1020 //196
                                heightButton: Screen.height*0.05925 //64
                                fontPointSize : Screen.width*0.007291 //14
                                sourceIcon: "qrc:/icons/image.svg"
                                sizeIcon : parent.height - Screen.height*0.0333 //36
                                textButton: "گالری"
                                disableButton:((access>>access_project_gallery)%2)?0:1
                                onBtnClicked:{
                                    if(lastProjectDetail[1]==="NULL") ArmanClass.notify("Error","پروژه ای وجود ندارد!")
                                    else btnGalleryClicked(lastProjectDetail[0], lastProjectDetail[1])
                                    //                                    let nameProject= lastProjectDetail[1]
                                    //                                    btnGalleryClicked(lastProjectDetail[0], nameProject)
                                }
                            }
                        }
                    }
                }
            }
        }

        Row{
            layoutDirection: Qt.RightToLeft
            width: parent.width
            height: parent.height*1/4
            Rectangle{
                width: parent.width/2
                height: parent.height
                color: "transparent"
                SystemHardwareStatus{

                }
            }
            Rectangle{
                width: parent.width/2
                height: parent.height
                color: "transparent"
                Rectangle{
                    width: parent.width - Screen.width*0.00833 //16
                    height: parent.height - Screen.height*0.01481 //16
                    color: MyStyle.colorBackground
                    radius: Screen.width*0.00416 //8
                    anchors.centerIn: parent
                    Column{
                        width: parent.width - Screen.width*0.0166 //32
                        anchors.centerIn: parent
                        spacing: Screen.height*0.01481 //16
                        Row{
                            layoutDirection: Qt.RightToLeft
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: Screen.width*0.002083 //4
                            Text {
                                text: "ساعت سیستم :"
                                color: MyStyle.colorText
                                font.pointSize: Screen.width*0.007291 //14
                                font.styleName: "Medium"
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: dateTime
                                color: MyStyle.colorText
                                font.pointSize: Screen.width*0.0125 //24
                                font.styleName: "Bold"
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                        Row{
                            layoutDirection: Qt.RightToLeft
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: Screen.width*0.002083  //4
                            Text {
                                text: "زمان روشن بودن سیستم :"
                                color: MyStyle.colorText
                                font.pointSize: Screen.width*0.007291 //14
                                font.styleName: "Medium"
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: upTime
                                color: MyStyle.colorText
                                font.pointSize: Screen.width*0.01041 //20
                                font.styleName: "Bold"
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                    }
                }
            }
        }
    }
}
