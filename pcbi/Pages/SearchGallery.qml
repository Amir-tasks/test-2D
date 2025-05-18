import QtQuick 2.9
import QtQuick.Window 2.3
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.15
import QtQuick.Controls 1.4 as C1
import "qrc:/"
import "qrc:/Component/Base/"
import "qrc:/Component/Combination"
Item {
    id: item

    property string selectTheme : MyStyle.colorStyle
    property real totalRam : SystemStat.get_total_ram()
    property int totalStorage: SystemStat.get_fs_capacity("/")
    property var device
    property int deviceCount
    signal btnCalibrationClicked
    property string help_file_path:"file:///usr/share/amf/pcbi/p10x/"+ArmanClass.getPname().toLowerCase()+"/search.pdf"
    property string destination
    property int access
    readonly property int access_dashboard_view: 0
    readonly property int access_user_view: 1
    readonly property int access_user_add: 2
    readonly property int access_user_edit: 3
    readonly property int access_user_del: 4
    readonly property int access_project_view: 5
    readonly property int access_project_add: 6
    readonly property int access_project_edit: 7
    readonly property int access_project_del: 8
    readonly property int access_customer_view: 9
    readonly property int access_customer_add: 10
    readonly property int access_customer_edit: 11
    readonly property int access_customer_del: 12
    readonly property int access_settings_view: 13
    readonly property int access_roles: 14
    readonly property int access_calibration: 15
    readonly property int access_log: 16
    readonly property int access_camera: 17
    readonly property int access_project_gallery: 18
    readonly property int access_project_imaging: 19
    property var projectLists: []
    property var userLists: []
    property var labelLists: []


    Component.onCompleted: {
        getusers()
        getprojs()
        getlabels()
    }

    function getusers(){
        userLists = []
        userLists = DatabaseHandler.userListWithId()
        if(userLists[0]===-1) {
            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۶۱)")
            return;
        }
        for(var i=0 ; i < userLists.length ; i++){
            var myArray = userLists[i].split(";");
            listModelUsers1.insert(i ,{"key": myArray[1], "value":myArray[0]})

        }
    }

    function getusersByName(name){
        listModelUsers1.clear()
        for(var i=0 ; i < userLists.length ; i++){
            var myArray = userLists[i].split(";");
            let result = myArray[1].indexOf(name)
            if (name === "") {
                listModelUsers1.insert(i ,{"key": myArray[1], "value":myArray[0]})
            } else if (result !== -1) {
                listModelUsers1.append({"key": myArray[1], "value":myArray[0]})
            }
        }
    }

    function getprojs(){
        projectLists = []
        projectLists = DatabaseHandler.projectListWithId()
        if(projectLists[0]===-1) {
            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۶۲)")
            return;
        }
        for(var i=0 ; i < projectLists.length ; i++){
            var myArray = projectLists[i].split(";");
            listModelProjs1.insert(i ,{"key": myArray[1], "value":myArray[0]})
        }
    }

    function getprojsByName(name){
        listModelProjs1.clear()
        for(var i=0 ; i < projectLists.length ; i++){
            var myArray = projectLists[i].split(";")
            let result = myArray[1].indexOf(name)
            if (name === "") {
                listModelProjs1.insert(i ,{"key": myArray[1], "value":myArray[0]})
            } else if (result !== -1) {
                listModelProjs1.append({"key": myArray[1], "value":myArray[0]})
            }
        }
    }

    function getlabels(){
        labelLists = DatabaseHandler.labelList()
        if(labelLists[0]===-1) {
            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۶۳)")
            return;
        }
        for(var i=0 ; i < labelLists.length ; i++){
            listModelLabel1.insert(i ,{"key": labelLists[i], "value":labelLists[i]})
        }
    }

    function getlabelsByName(name){
        listModelLabel1.clear()
        for(var i=0 ; i < labelLists.length ; i++){
            let result = labelLists[i].indexOf(name)
            if (name === "") {
                listModelLabel1.insert(i ,{"key": labelLists[i], "value":labelLists[i]})
            } else if (result !== -1) {
                listModelLabel1.append({"key": labelLists[i], "value":labelLists[i]})
            }
        }
    }

    function updatesearch(){
        galleryinsearch.projectIds= [projectName1.currentValue,projectName2.currentValue,projectName3.currentValue]
        galleryinsearch.userIds= [userName1.currentValue,userName2.currentValue,userName3.currentValue]
        galleryinsearch.labels= [label1.currentValue,label2.currentValue,label3.currentValue]
//        console.log("galleryinsearch.projectIds = "+galleryinsearch.projectIds)
//        console.log("galleryinsearch.userIds = "+galleryinsearch.userIds)
//        console.log("galleryinsearch.labels = "+galleryinsearch.labels)
        galleryinsearch.galleryupdate()
    }
    Column{
        width: parent.width*0.97
        height: parent.height
        leftPadding: Screen.width*0.03
        spacing: Screen.height*0.01481 //16

        Row{
            layoutDirection: Qt.RightToLeft
            height: Screen.height*0.06666 //72
            width: parent.width
            Column{
                width: parent.width
                anchors.verticalCenter: parent.verticalCenter
                spacing: Screen.height*0.0074 //8
                //                anchors.right: parent.right
                topPadding: Screen.height*0.02222 //24
                Text {
                    width: parent.width
                    text: "جستجوی تصاویر"
                    font.pointSize: Screen.width*0.01
                    font.styleName: "Bold"
                    //                    anchors.verticalCenter: parent.verticalCenter
                    color: MyStyle.colorText
                }
                Text {
                    width: parent.width
                    anchors.right: parent.right
                    text: "در این صفحه می‌توانید کل تصاویر موجود در سامانه را جستجو کنید."
                    font.pointSize: Screen.width*0.0052 //10

                    wrapMode : Text.WordWrap
                    color: MyStyle.colorText
                }
            }
            MyIcon{
                sourceIcon: "qrc:/icons/help-circle.svg"
                colorIcon: MyStyle.colorPrimary
                sizeIcon: Screen.width*0.01875//36
                anchors.verticalCenter: parent.verticalCenter
                MouseArea{
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Qt.openUrlExternally(help_file_path)
                }
            }
        }

        Rectangle{
            width: parent.width
            height: parent.height*0.9
            color: MyStyle.colorBackground
            radius: Screen.width*0.00833 //16


            Column{
                width: parent.width
                spacing: Screen.height*0.01481 //16
                padding: Screen.height*0.01
                Row{
                    width: parent.width*0.99
                    layoutDirection: Qt.RightToLeft

                    Text {
                        text: "انتخاب فیلترها:"
                        font.pointSize: Screen.width*0.007291 //14
                        color: MyStyle.colorText
                    }
                }
                Row{
                    width: parent.width*0.96
                    spacing: parent.width*0.01
                    layoutDirection: Qt.RightToLeft
                    Column{
                        width: parent.width/5
                        height: Screen.height*0.1851 //200
                        spacing: Screen.height*0.01481 //16
                        padding: Screen.height*0.01
                        Row{
                            width: parent.width
                            spacing: parent.width*0.005
                            layoutDirection: Qt.RightToLeft
                            Text {
                                width: parent.width/5
                                text: "پروژه"
                                anchors.verticalCenter: parent.verticalCenter
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }

                            MyTextField{
                                id : projectTextField
                                width:  parent.width*0.4
                                height: Screen.height*0.0333 //36
                                onTextEdited:{
                                    getprojsByName(projectTextField.text)
                                }
                            }
                        }
                        Row{
                            width: parent.width
                            spacing: parent.width*0.005
                            layoutDirection: Qt.RightToLeft
                            Text {
                                width: parent.width/5
                                text: "نام پروژه"
                                anchors.verticalCenter: parent.verticalCenter
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }

                            ComboBox{
                                id: projectName1
                                width: parent.width*0.4
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: ListModel {
                                    id: listModelProjs1
                                }
                                onActivated:updatesearch()
                            }
                            Image {
                                id:icon_rm_projectName1
                                visible: projectName1.currentIndex!==-1
                                width: parent.width*0.05
                                height: parent.width*0.05
                                anchors.verticalCenter: parent.verticalCenter
                                source: "qrc:/icons/error-circle.svg"
                                ColorOverlay {
                                    anchors.fill: icon_rm_projectName1
                                    source: icon_rm_projectName1
                                    color: "Red"
                                }
                                MouseArea{
                                    anchors.fill: parent
                                    onClicked: {
                                        projectName1.currentIndex=projectName2.currentIndex=projectName3.currentIndex=-1
                                        updatesearch()
                                    }
                                }
                            }
                        }
                        Row{
                            visible: projectName1.currentIndex!==-1
                            width: parent.width
                            spacing: parent.width*0.005
                            layoutDirection: Qt.RightToLeft
                            Text {
                                width: parent.width/5
                                text: "یا"
                                anchors.verticalCenter: parent.verticalCenter
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }

                            ComboBox{
                                id: projectName2
                                width: parent.width*0.4
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: listModelProjs1
                                onActivated:updatesearch()
                            }
                        }
                        Row{
                            visible: projectName2.currentIndex!==-1
                            width: parent.width
                            spacing: parent.width*0.005
                            layoutDirection: Qt.RightToLeft
                            Text {
                                width: parent.width/5
                                text: "یا"
                                anchors.verticalCenter: parent.verticalCenter
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }

                            ComboBox{
                                id: projectName3
                                width: parent.width*0.4
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: listModelProjs1
                                onActivated:updatesearch()
                            }
                        }
                    }

                    Column{
                        width: parent.width/5
                        height: Screen.height*0.1851 //200
                        spacing: Screen.height*0.01481 //16
                        padding: Screen.height*0.01
                        Row{
                            width: parent.width
                            spacing: parent.width*0.005
                            layoutDirection: Qt.RightToLeft
                            Text {
                                width: parent.width/5
                                text: "کاربر"
                                anchors.verticalCenter: parent.verticalCenter
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }

                            MyTextField{
                                id : userTextField
                                width:  parent.width*0.4
                                height: Screen.height*0.0333 //36
                                onTextEdited:{
                                    getusersByName(userTextField.text)
                                }
                            }
                        }
                        Row{
                            width: parent.width
                            spacing: parent.width*0.005
                            layoutDirection: Qt.RightToLeft
                            Text {
                                width: parent.width/5
                                text: "نام کاربر"
                                anchors.verticalCenter: parent.verticalCenter
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }

                           ComboBox{
                                id: userName1
                                width: parent.width*0.4
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: ListModel {
                                    id: listModelUsers1
                                }
                                onActivated:updatesearch()
                            }
                            Image {
                                id:icon_rm_userName1
                                visible: userName1.currentIndex!==-1
                                width: parent.width*0.05
                                height: parent.width*0.05
                                anchors.verticalCenter: parent.verticalCenter
                                source: "qrc:/icons/error-circle.svg"
                                ColorOverlay {
                                    anchors.fill: icon_rm_userName1
                                    source: icon_rm_userName1
                                    color: "Red"
                                }
                                MouseArea{
                                    anchors.fill: parent
                                    onClicked:{
                                        userName1.currentIndex=userName2.currentIndex=userName3.currentIndex=-1
                                        updatesearch()
                                    }
                                }
                            }
                        }
                        Row{
                            visible: userName1.currentIndex!==-1
                            width: parent.width
                            spacing: parent.width*0.005
                            layoutDirection: Qt.RightToLeft
                            Text {
                                width: parent.width/5
                                text: "یا"
                                anchors.verticalCenter: parent.verticalCenter
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }

                            ComboBox{
                                id: userName2
                                width: parent.width*0.4
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: listModelUsers1
                                onActivated:updatesearch()
                            }
                        }
                        Row{
                            visible: userName2.currentIndex!==-1
                            width: parent.width
                            spacing: parent.width*0.005
                            layoutDirection: Qt.RightToLeft
                            Text {
                                width: parent.width/5
                                text: "یا"
                                anchors.verticalCenter: parent.verticalCenter
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }

                            ComboBox{
                                id: userName3
                                width: parent.width*0.4
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: listModelUsers1
                                onActivated:updatesearch()
                            }
                        }
                    }

                    Column{
                        width: parent.width/5
                        height: Screen.height*0.1851 //200
                        spacing: Screen.height*0.01481 //16
                        padding: Screen.height*0.01
                        Row{
                            width: parent.width
                            spacing: parent.width*0.005
                            layoutDirection: Qt.RightToLeft
                            Text {
                                width: parent.width/5
                                text: "برچسب"
                                anchors.verticalCenter: parent.verticalCenter
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }

                            MyTextField{
                                id : lableTextField
                                width:  parent.width*0.4
                                height: Screen.height*0.0333 //36
                                onTextEdited:{
                                    getlabelsByName(lableTextField.text)
                                }
                            }
                        }
                        Row{
                            width: parent.width
                            spacing: parent.width*0.005
                            layoutDirection: Qt.RightToLeft
                            Text {
                                width: parent.width/5
                                text: "برچسب"
                                anchors.verticalCenter: parent.verticalCenter
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }

                            ComboBox{
                                id: label1
                                width: parent.width*0.4
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: ListModel {
                                    id: listModelLabel1
                                }
                                onActivated:updatesearch()
                            }
                            Image {
                                id:icon_rm_label1
                                visible: label1.currentIndex!==-1
                                width: parent.width*0.05
                                height: parent.width*0.05
                                anchors.verticalCenter: parent.verticalCenter
                                source: "qrc:/icons/error-circle.svg"
                                ColorOverlay {
                                    anchors.fill: icon_rm_label1
                                    source: icon_rm_label1
                                    color: "Red"
                                }
                                MouseArea{
                                    anchors.fill: parent
                                    onClicked: {
                                        label1.currentIndex=label2.currentIndex=label3.currentIndex=-1
                                        updatesearch()
                                    }
                                }
                            }
                        }
                        Row{
                            visible: label1.currentIndex!==-1
                            width: parent.width
                            spacing: parent.width*0.005
                            layoutDirection: Qt.RightToLeft
                            Text {
                                width: parent.width/5
                                text: "یا"
                                anchors.verticalCenter: parent.verticalCenter
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }

                            ComboBox{
                                id: label2
                                width: parent.width*0.4
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: listModelLabel1
                                onActivated:updatesearch()
                            }
                        }
                        Row{
                            visible: label2.currentIndex!==-1
                            width: parent.width
                            spacing: parent.width*0.005
                            layoutDirection: Qt.RightToLeft
                            Text {
                                width: parent.width/5
                                text: "یا"
                                anchors.verticalCenter: parent.verticalCenter
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }

                            ComboBox{
                                id: label3
                                width: parent.width*0.4
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: listModelLabel1
                                onActivated:updatesearch()
                            }
                        }
                    }

                    Column{
                        width: parent.width/5
                        spacing: Screen.height*0.01481 //16
                        padding: Screen.height*0.01
                        visible: false
                        Row{
                            width: parent.width
                            spacing: parent.width*0.005
                            layoutDirection: Qt.RightToLeft
                            Text {
                                text: "از تاریخ"
                                anchors.verticalCenter: parent.verticalCenter
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }
                            MyComboBox{
                                id: year1
                                width: parent.width*0.2
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: ListModel {
                                    id: listModelYear1
                                }
                            }
                            MyComboBox{
                                id: month1
                                width: parent.width*0.2
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: ListModel {
                                    id: listModelMonth1
                                    ListElement { value: "1"; key: "فروردین" }
                                    ListElement { value: "2"; key: "اردیبهشت" }
                                    ListElement { value: "3"; key: "خرداد" }
                                    ListElement { value: "4"; key: "تیر" }
                                    ListElement { value: "5"; key: "مرداد" }
                                    ListElement { value: "6"; key: "شهریور" }
                                    ListElement { value: "7"; key: "مهر" }
                                    ListElement { value: "8"; key: "آبان" }
                                    ListElement { value: "9"; key: "آذر" }
                                    ListElement { value: "10"; key: "دی" }
                                    ListElement { value: "11"; key: "بهمن" }
                                    ListElement { value: "12"; key: "اسفند" }
                                }
                            }
                            MyComboBox{
                                id: day
                                width: parent.width*0.2
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: ListModel {
                                    id: listModelDay1
                                }
                            }
                            Text {
                                text: "ساعت"
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }
                            MyComboBox{
                                id: hour1
                                width: parent.width*0.125
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: ListModel {
                                    id: listModelHoure1
                                }
                            }
                            MyComboBox{
                                id: minute1
                                width: parent.width*0.125
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: ListModel {
                                    id: listModelMinute1
                                }
                            }
                            MyComboBox{
                                id: second1
                                width: parent.width*0.125
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: ListModel {
                                    id: listModelSecond1
                                }
                            }
                        }
                        Row{
                            width: parent.width
                            spacing: parent.width*0.005
                            layoutDirection: Qt.RightToLeft
                            Text {
                                text: "تا تاریخ"
                                anchors.verticalCenter: parent.verticalCenter
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }
                            MyComboBox{
                                id: year2
                                width: parent.width*0.125
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: ListModel {
                                    id: listModelYear2
                                }
                            }
                            MyComboBox{
                                id: month2
                                width: parent.width*0.125
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: ListModel {
                                    id: listModelMonth2
                                    ListElement { value: "1"; key: "فروردین" }
                                    ListElement { value: "2"; key: "اردیبهشت" }
                                    ListElement { value: "3"; key: "خرداد" }
                                    ListElement { value: "4"; key: "تیر" }
                                    ListElement { value: "5"; key: "مرداد" }
                                    ListElement { value: "6"; key: "شهریور" }
                                    ListElement { value: "7"; key: "مهر" }
                                    ListElement { value: "8"; key: "آبان" }
                                    ListElement { value: "9"; key: "آذر" }
                                    ListElement { value: "10"; key: "دی" }
                                    ListElement { value: "11"; key: "بهمن" }
                                    ListElement { value: "12"; key: "اسفند" }
                                }
                            }
                            MyComboBox{
                                id: day2
                                width: parent.width*0.125
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: ListModel {
                                    id: listModelDay2
                                }
                            }
                            Text {
                                text: "ساعت"
                                font.pointSize: Screen.width*0.007291 //14
                                color: MyStyle.colorText
                            }
                            MyComboBox{
                                id: hour2
                                width: parent.width*0.125
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: ListModel {
                                    id: listModelHoure2
                                }
                            }
                            MyComboBox{
                                id: minute2
                                width: parent.width*0.125
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: ListModel {
                                    id: listModelMinute2
                                }
                            }
                            MyComboBox{
                                id: second2
                                width: parent.width*0.125
                                font.pointSize: Screen.width*0.00625 //12
                                textRole: "key"
                                valueRole: "value"
                                model: ListModel {
                                    id: listModelSecond2
                                }
                            }
                        }
                    }
                }

                Rectangle{//Divider
                    width: parent.width *0.97
                    height: parent.height *0.002
                    color: MyStyle.colorPrimaryLight
                    opacity: 0.2
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Rectangle{
                    width: parent.width *0.97
                    height:parent.height*0.68
                    color: "transparent"
                    anchors.horizontalCenter: parent.horizontalCenter
                    Gallery_in_search{
                        id: galleryinsearch
                        //                        anchors.centerIn: parent
                        width: parent.width
                        height:parent.height
                        anchors.horizontalCenter: parent.horizontalCenter
                        projectIds: [projectName1.currentKey,projectName2.currentKey,projectName3.currentKey]
                        projectNames: [projectName1.currentValue,projectName2.currentValue,projectName3.currentValue,projectTextField.text]
                        userIds: [userName1.currentKey,userName2.currentKey,userName3.currentKey]
                        userNames: [userName1.currentValue,userName2.currentValue,userName3.currentValue]
                        labels: [label1.currentValue,label2.currentValue,label3.currentValue]
                        //                        Connections{
                        //                            target:projectName1
                        //                            function  (){
                        //                                galleryupdate()
                        //                            }
                        //                            }
                    }
                }
            }
        }
    }
}
