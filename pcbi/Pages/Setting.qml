import QtQuick 2.9
import QtQuick.Window 2.3
import QtQuick.Controls 2.5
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
    property string help_file_path:"file:///usr/share/amf/pcbi/p10x/"+ArmanClass.getPname().toLowerCase()+"/settings.pdf"
    property string projectName1: (ArmanClass.getPname() === "") ? "P103" : ArmanClass.getPname()
    property string destination
    property int access
    property string textSerial1: ""
    property string textSerial2: ""
    property string gcu_status: "GCU_status"
    property string ccu_status: "CCU_status"
    property string projectName: ArmanClass.getPluginname()
    property var statesValues: ArmanClass.getSerials("n19A322")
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
    PopupGCUStatus{
        id: gcuStatusPopup
    }

    PopupCCUStatus {
        id: ccuStatusPopup
    }

    PopupSettingShooting{
        id: settingShootingPopup
    }

    AlertPopupWithAction{
        id: popupChangeTheme
        anchors.centerIn: parent
        height: Screen.height/6
        modal: true
        focus: true
        textAlert: "آیا از تغییر تم مطمئن هستید؟\n(برای تغییر تم نرم افزار باید مجدد راه اندازی شود)"
        property string selectThemePopup : "dark"
        onOkBtnClicked:{
            MyStyle.colorStyle = popupChangeTheme.selectThemePopup
            item.selectTheme = popupChangeTheme.selectThemePopup
            let errorcode=DatabaseHandler.setTheme(item.selectTheme)
            if(errorcode===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۱۹)")
            popupChangeTheme.close()
        }
    }

    AlertPopupForcedAction{
        id: popupChangeIPCameraURI
        anchors.centerIn: parent
        height: Screen.height/6
        modal: true
        focus: true
        textAlert: "برای اعمال تغییر تنظیمات دوربین، نرم افزار باید مجدد راه اندازی شود"
        property string selectThemePopup : "dark"
        onOkBtnClicked:{
            popupChangeIPCameraURI.close()
            Qt.quit();
        }
    }

    AlertPopupWithAction{
        property int index
        id: popupResetCalibrtion
        anchors.centerIn: parent
        width: Screen.width/5
        height: Screen.height/6
        modal: true
        focus: true
        textAlert: "آیا از ریست کردن تنظیمات کالیبریشن مطمئن هستید؟"
        onOkBtnClicked:{
        }
    }

    LoadingPopup{
        id: popupLeakCheck
        anchors.centerIn: parent
        modal: true
        focus: true
        haveCancelButton: true
        textAlert: "در حال بررسی Leak"
        onCancelBtnClicked:{
            GCUHandler.cancelLeakCheck()
            ArmanClass.notify("Info","دستور لغو leak check به مولد ارسال شد")
        }
    }

    AlertPopupWithAction{
        id: popupUpdate
        anchors.centerIn: parent
        width: Screen.width/5
        height: Screen.height/6
        modal: true
        focus: true
        textAlert: "نرم افزار با استفاده از فایل\n"+destination+"\nبه روزرسانی خواهد شد. آیا مطمئن هستید؟ "
        onOkBtnClicked:{
            close()
        }
    }

    ExportFileDialog{
        id : logFileDialog
        visible: false
        onAccepted: {
            destination = logFileDialog.fileUrls.toString().slice(7)//+"/"+pname+"/"+Qt.formatDateTime(new Date(), "yyMMdd")
            //            var amount = ArmanClass.getLogSize()
            //            var freeStr = free
            //            if (FileManager.amountValidation(amount , freeStr)===false){

            //                ArmanClass.notify("Warning" ,'ظرفیت‌خالی‌دستگاه کافی نیست')
            //            }
            if (ArmanClass.urlExistance(destination)===false)
                ArmanClass.notify("Warning" , 'مسیر انتخاب شده وجود ندارد!')
            else{
                //                progressBar.visible = true
                //                status = 1
                FileManager.logFilescopy( destination)
                ArmanClass.notify("Infi" , 'فایل لاگ ذخیره شد.')
            }
        }
    }

    ExportFileDialog{
        id : updateFileDialog
        visible: false
        nameFilters:"Zip files(*.zip)"
        //        selectedNameFilter.index: 1
        selectFolder: false
        onAccepted: {
            destination = updateFileDialog.fileUrls.toString().slice(7)
            popupUpdate.open()
        }
    }

    Column{
        width: parent.width - Screen.width*0.0125 //24
        height: parent.height - Screen.height*0.0444 //48
        leftPadding: Screen.width*0.0125 //24
        spacing: Screen.height*0.01481 //16
        Row{
            height: Screen.height*0.06666 //72
            width: parent.width
            Column{
                width: parent.width/3
                anchors.verticalCenter: parent.verticalCenter
                spacing: Screen.height*0.0074 //8
                anchors.right: parent.right
                topPadding: Screen.height*0.02222 //24
                Text {
                    width: parent.width
                    anchors.right: parent.right
                    text: "تنظیمات"
                    font.pointSize: Screen.width*0.01041 //20
                    font.styleName: "Bold"
                    color: MyStyle.colorText
                }
                Text {
                    width: parent.width
                    anchors.right: parent.right
                    text: "در این صفحه می‌توانید تنظمات نرم افزار تغییر دهید"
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
                anchors.left: parent.left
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
            height: parent.height-Screen.height*0.05925 //64
            color: MyStyle.colorBackground
            radius: Screen.width*0.00833 //16

            Component{
                id: configSystem
                Column{
                    spacing: Screen.height*0.01481 //16
                    Row{
                        layoutDirection: Qt.RightToLeft
                        width: parent.width-Screen.width*0.00833 //16
                        height: Screen.height*0.1666 //180
                        Rectangle{
                            width: parent.width
                            height: parent.height
                            color: MyStyle.colorBackground
                            radius: Screen.width*0.004166 //8
                            Column{
                                width: parent.width-Screen.width*0.01875//36
                                height: parent.height-Screen.height*0.02222 //24
                                padding: Screen.width*0.00625 //12
                                rightPadding: Screen.width*0.0125 //24
                                spacing: Screen.width*0.00625 //12
                                Column{
                                    width: parent.width
                                    spacing: Screen.height*0.0074 //8
                                    Row{
                                        layoutDirection: Qt.RightToLeft
                                        width: parent.width
                                        spacing: Screen.width*0.00625 //12
                                        MyIcon {
                                            sizeIcon: Screen.width*0.0125 //24
                                            sourceIcon: "qrc:/icons/info.svg"
                                            colorIcon: MyStyle.colorText
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                        Text {
                                            text: "مشخصات سیستم"
                                            font.pointSize: Screen.width*0.00833 //16
                                            font.styleName: "Bold"
                                            color: MyStyle.colorText
                                        }
                                    }
                                    Row{
                                        layoutDirection: Qt.RightToLeft
                                        width: parent.width
                                        Text {
                                            text: "در این قسمت مشخصات سیستم قابل مشاهده است"
                                            font.pointSize: Screen.width*0.00625 //12

                                            color: MyStyle.colorText
                                        }
                                    }
                                }
                                Row{
                                    layoutDirection: Qt.RightToLeft
                                    width: parent.width
                                    Text {
                                        text: "رم :  "
                                        font.pointSize: Screen.width*0.00833 //16

                                        color: MyStyle.colorText
                                        anchors.verticalCenter: parent.verticalCenter

                                    }
                                    Text {
                                        text: totalRam
                                        font.pointSize: Screen.width*0.01041 //20
                                        font.styleName: "Bold"
                                        color: MyStyle.colorText
                                        anchors.verticalCenter: parent.verticalCenter

                                    }
                                    Text {
                                        text: "  گیگابایت"
                                        font.pointSize: Screen.width*0.01041 //20
                                        font.styleName: "Bold"
                                        color: MyStyle.colorText
                                        anchors.verticalCenter: parent.verticalCenter

                                    }
                                }
                                Row{
                                    layoutDirection: Qt.RightToLeft
                                    width: parent.width
                                    Text {
                                        text: "فضای حافظه دستگاه :  "
                                        font.pointSize: Screen.width*0.00833 //16

                                        color: MyStyle.colorText
                                        anchors.verticalCenter: parent.verticalCenter
                                    }

                                    Text {
                                        text: totalStorage
                                        font.pointSize: Screen.width*0.01041 //20
                                        font.styleName: "Bold"
                                        color: MyStyle.colorText
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Text {
                                        text: "  گیگابایت"
                                        font.pointSize: Screen.width*0.01041 //20
                                        font.styleName: "Bold"
                                        color: MyStyle.colorText
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                            }
                        }
                    }
                    Rectangle{//Divider
                        width: parent.width - Screen.width*0.01666 //32
                        height: 1 + Screen.height*0.000925 //1
                        color: MyStyle.colorPrimaryLight
                        opacity: 0.2
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                    Row{
                        layoutDirection: Qt.RightToLeft
                        width: parent.width-Screen.width*0.00833 //16
                        height: Screen.height*0.2296 //248
                        Column{
                            width: parent.width-Screen.width*0.01875//36
                            height: parent.height-Screen.height*0.02222 //24
                            padding: Screen.width*0.00625 //12
                            rightPadding: Screen.width*0.0125 //24
                            spacing: Screen.height*0.0111 //12

                            Column{
                                id: titleTheme
                                width: parent.width
                                spacing: Screen.height*0.0074 //8
                                Row{
                                    layoutDirection: Qt.RightToLeft
                                    width: parent.width
                                    spacing: Screen.width*0.00625 //12
                                    MyIcon {
                                        sizeIcon: Screen.width*0.0125 //24
                                        sourceIcon: "qrc:/icons/theme.svg"
                                        colorIcon: MyStyle.colorText
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Text {
                                        text: "قالب"
                                        font.pointSize: Screen.width*0.00833 //16
                                        font.styleName: "Bold"
                                        color: MyStyle.colorText
                                    }
                                }
                                Row{
                                    layoutDirection: Qt.RightToLeft
                                    width: parent.width
                                    rightPadding: Screen.width*0.0125 //24
                                    Text {
                                        text: "قالب مورد نظر خود را انتخاب نمایید"
                                        font.pointSize: Screen.width*0.00625 //12
                                        color: MyStyle.colorText
                                    }
                                }
                            }
                            Row{
                                layoutDirection: Qt.RightToLeft
                                width: parent.width
                                height: parent.height- titleTheme.height

                                Column{
                                    width: parent.height-Screen.height*0.02222 //24
                                    height: parent.height-Screen.height*0.02222 //24
                                    spacing: Screen.height*0.0074 //8
                                    Rectangle{
                                        id: darkTheme1
                                        width: parent.height- titleTheme1.height
                                        height: parent.height- titleTheme1.height
                                        color: MyStyle.colorBackgroundDarkTheme1
                                        radius: Screen.width*0.004166 //8
                                        border.width: (item.selectTheme === "1") ? Screen.width*0.00104 /*2*/ : 0
                                        border.color: MyStyle.colorPrimary
                                        Rectangle{
                                            width: parent.width - Screen.width*0.0125 //24
                                            height: parent.height/8
                                            anchors{
                                                horizontalCenter: parent.horizontalCenter
                                                bottom: parent.bottom
                                                bottomMargin: Screen.height*0.0111 //12
                                            }
                                            color: MyStyle.colorPrimaryDarkTheme
                                            radius: Screen.width*0.00208 //4
                                        }
                                        MouseArea{
                                            anchors.fill: parent
                                            cursorShape: "PointingHandCursor"
                                            onClicked:{
                                                if (item.selectTheme !== "1"){
                                                    popupChangeTheme.selectThemePopup = "1"
                                                    popupChangeTheme.open()

                                                }
                                            }
                                        }
                                    }
                                    Text {
                                        id : titleTheme1
                                        anchors.horizontalCenter: darkTheme1.horizontalCenter
                                        text: "تم تیره-سرمه‌ای"
                                        font.pointSize: Screen.width*0.00625 //12

                                        color: MyStyle.colorText
                                    }
                                }
                                Column{
                                    width: parent.height-Screen.height*0.02222 //24
                                    height: parent.height-Screen.height*0.02222 //24
                                    spacing: Screen.height*0.0074 //8
                                    Rectangle{
                                        id: lightTheme1
                                        width: parent.height- titleTheme2.height
                                        height: parent.height- titleTheme2.height
                                        color: MyStyle.colorBackgroundLightTheme1
                                        radius: Screen.width*0.004166 //8
                                        border.width: (item.selectTheme === "3") ? Screen.width*0.00104 /*2*/ : 0
                                        border.color: MyStyle.colorPrimary
                                        Rectangle{
                                            width: parent.width -Screen.width*0.0125 //24
                                            height: parent.height/8
                                            anchors{
                                                horizontalCenter: parent.horizontalCenter
                                                bottom: parent.bottom
                                                bottomMargin: Screen.height*0.0111 //12
                                            }
                                            color: MyStyle.colorPrimaryLightTheme
                                            radius: Screen.width*0.00208 //4
                                        }
                                        MouseArea{
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: "PointingHandCursor"
                                            onClicked: {
                                                if (item.selectTheme !== "3"){
                                                    popupChangeTheme.selectThemePopup = "3"
                                                    popupChangeTheme.open()
                                                }
                                            }
                                        }
                                    }
                                    Text {
                                        id : titleTheme2
                                        anchors.horizontalCenter: lightTheme1.horizontalCenter
                                        text: "تم روشن-آبی"
                                        font.pointSize: Screen.width*0.00625 //12

                                        color: MyStyle.colorText
                                    }
                                }
                                Column{
                                    width: parent.height-Screen.height*0.02222 //24
                                    height: parent.height-Screen.height*0.02222 //24
                                    spacing: Screen.height*0.0074 //8
                                    Rectangle{
                                        id: lightTheme3
                                        width: parent.height-titleTheme3.height
                                        height: parent.height-titleTheme3.height
                                        color: MyStyle.colorBackgroundLight1Theme1
                                        radius: Screen.width*0.004166 //8
                                        border.width: (item.selectTheme === "4") ? Screen.width*0.00104 /*2*/ : 0
                                        border.color: MyStyle.colorPrimary
                                        Rectangle{
                                            width: parent.width - Screen.width*0.0125 //24
                                            height: parent.height/8
                                            anchors{
                                                horizontalCenter: parent.horizontalCenter
                                                bottom: parent.bottom
                                                bottomMargin: Screen.height*0.0111 //12
                                            }
                                            color: MyStyle.colorPrimaryLight1Theme
                                            radius: Screen.width*0.00208 //4
                                        }
                                        MouseArea{
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: "PointingHandCursor"
                                            onClicked: {
                                                if (item.selectTheme !== "4"){
                                                    popupChangeTheme.selectThemePopup = "4"
                                                    popupChangeTheme.open()
                                                }
                                            }
                                        }
                                    }
                                    Text {
                                        id : titleTheme3
                                        anchors.horizontalCenter: lightTheme3.horizontalCenter
                                        text: "تم روشن-کرم"
                                        font.pointSize: Screen.width*0.00625 //12

                                        color: MyStyle.colorText
                                    }
                                }
                                Column{
                                    width: parent.height-Screen.height*0.02222 //24
                                    height: parent.height-Screen.height*0.02222 //24
                                    spacing: Screen.height*0.0074 //8
                                    Rectangle{
                                        id: darkTheme2
                                        width: parent.height-titleTheme4.height
                                        height: parent.height-titleTheme4.height
                                        color: MyStyle.colorBackgroundDark1Theme1
                                        radius: Screen.width*0.004166 //8
                                        border.width: (item.selectTheme === "2") ? Screen.width*0.00104 /*2*/ : 0
                                        border.color: MyStyle.colorPrimary
                                        Rectangle{
                                            width: parent.width -Screen.width*0.0125 //24
                                            height: parent.height/8
                                            anchors{
                                                horizontalCenter: parent.horizontalCenter
                                                bottom: parent.bottom
                                                bottomMargin: Screen.height*0.0111 //12
                                            }
                                            color: MyStyle.colorPrimaryDark1Theme
                                            radius: Screen.width*0.00208 //4
                                        }
                                        MouseArea{
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: "PointingHandCursor"
                                            onClicked: {
                                                if (item.selectTheme !== "2"){
                                                    popupChangeTheme.selectThemePopup = "2"
                                                    popupChangeTheme.open()
                                                }
                                            }
                                        }
                                    }
                                    Text {
                                        id : titleTheme4
                                        anchors.horizontalCenter: darkTheme2.horizontalCenter
                                        text: "تم تیره-بنفش"
                                        font.pointSize: Screen.width*0.00625 //12
                                        color: MyStyle.colorText
                                    }
                                }
                            }
                        }
                    }
                    Rectangle{//Divider
                        width: parent.width - Screen.width*0.01666 //32
                        height: 1 + Screen.height*0.000925 //1
                        color: MyStyle.colorPrimaryLight
                        opacity: 0.2
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                    Column{
                        visible: ((ArmanClass.getPname() === "P103") ? false : true)
                        id: plugin
                        width: parent.width
                        spacing: Screen.height*0.0074 //8
                        Row{
                            layoutDirection: Qt.RightToLeft
                            width: parent.width
                            spacing: Screen.width*0.00625 //12
                            MyIcon {
                                sizeIcon: Screen.width*0.0125 //24
                                //                                    sourceIcon: "qrc:/icons/theme.svg"
                                colorIcon: MyStyle.colorText
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: "پلاگین"
                                font.pointSize: Screen.width*0.00833 //16
                                font.styleName: "Bold"
                                color: MyStyle.colorText
                            }
                        }
                        Row{
                            layoutDirection: Qt.RightToLeft
                            width: parent.width
                            rightPadding: Screen.width*0.0125 //24
                            Text {
                                text: "پلاگین مورد نظر دستگاه خود را انتخاب کنید"
                                font.pointSize: Screen.width*0.00625 //12
                                color: MyStyle.colorText
                            }
                        }
                    }

                    Row {
                        visible: ((ArmanClass.getPname() === "P103") ? false : true)
                        layoutDirection: Qt.LeftToRight
                        id:plug
                        RadioButton {
                            text: qsTr("MiniCt")
                            checked: (ArmanClass.getPluginname() === "MiniCt") ? true : false
                            onClicked: {
                                ArmanClass.setPluginname("MiniCt")
                                CCUHandler.setCcuVersion(3)
                            }
                        }
                        RadioButton {
                            text: qsTr("None")
                            checked: (ArmanClass.getPluginname() !== "MiniCt") ? true : false
                            onClicked: {
                                ArmanClass.setPluginname(ArmanClass.getPname())
                                CCUHandler.setCcuVersion(2)
                            }
                        }
                    }
                }
            }
            Component{
                id: updateLog
                
                Row{
                    layoutDirection: Qt.RightToLeft
                    width: idStackView.width-Screen.width*0.00833 //16
                    height: Screen.height*0.13703 //148
                    spacing: Screen.width*0.00833 //16
                    Rectangle{
                        width: (parent.width-parent.spacing)/2
                        height: parent.height
                        color: MyStyle.colorBackground
                        radius: Screen.width*0.004166 //8
                        Column{
                            width: parent.width-Screen.width*0.01875//36
                            height: parent.height-Screen.height*0.02222 //24
                            padding: Screen.height*0.0111 //12
                            rightPadding: Screen.width*0.0125 //24
                            spacing: Screen.height*0.0111 //12
                            Column{
                                width: parent.width
                                spacing: Screen.height*0.0074 //8
                                Row{
                                    layoutDirection: Qt.RightToLeft
                                    width: parent.width
                                    spacing: Screen.width*0.00625 //12
                                    MyIcon {
                                        sizeIcon: Screen.width*0.0125 //24
                                        sourceIcon: "qrc:/icons/download.svg"
                                        colorIcon: MyStyle.colorText
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Text {
                                        text: "بروزرسانی نرم‌افزار"
                                        font.pointSize: Screen.width*0.00833 //16
                                        font.styleName: "Bold"
                                        color: MyStyle.colorText
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                                Row{
                                    layoutDirection: Qt.RightToLeft
                                    width: parent.width
                                    Text {
                                        text: "با انتخاب فایل مربوطه می‌توانید نرم‌افزار را بروزرسانی کنید."
                                        font.pointSize: Screen.width*0.00625 //12
                                        color: MyStyle.colorText
                                    }
                                }
                                Row{
                                    layoutDirection: Qt.RightToLeft
                                    width: parent.width
                                    ListModel{
                                        id:listUpdateDevice
                                    }
                                    MyButton{
                                        id : softwareUpdater

                                        widthButton:Screen.width*0.075 //144
                                        heightButton: Screen.height*0.0444 //48
                                        textButton : "بروزرسانی"
                                        fontPointSize : Screen.width*0.00729 //14
                                        onBtnClicked :{
                                            updateFileDialog.open()
                                        }

                                    }
                                }
                            }
                        }
                    }
                    Rectangle{
                        width: (parent.width-parent.spacing)/2
                        height: parent.height
                        color: MyStyle.colorBackground
                        radius: Screen.width*0.004166 //8
                        Column{
                            width: parent.width-Screen.width*0.01875//36
                            height: parent.height-Screen.height*0.02222 //24
                            padding: Screen.height*0.0111 //12
                            rightPadding: Screen.width*0.0125 //24
                            spacing: Screen.height*0.0111 //12
                            Column{
                                width: parent.width
                                spacing: Screen.height*0.0074 //8
                                Row{
                                    layoutDirection: Qt.RightToLeft
                                    width: parent.width
                                    spacing: Screen.width*0.00625 //12
                                    MyIcon {
                                        sizeIcon: Screen.width*0.0125 //24
                                        sourceIcon: "qrc:/icons/file-info-alt.svg"
                                        colorIcon: MyStyle.colorText
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Text {
                                        text: "خروجی لاگ‌ها"
                                        font.pointSize: Screen.width*0.00833 //16
                                        font.styleName: "Bold"
                                        color: MyStyle.colorText
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                                Row{
                                    layoutDirection: Qt.RightToLeft
                                    width: parent.width
                                    Text {
                                        text: "خروجی لاگ‌های ثبت شده را به مسیر مورد نظر خود انتقال دهید."
                                        font.pointSize: Screen.width*0.00625 //12
                                        color: MyStyle.colorText
                                    }
                                }
                                Row{
                                    layoutDirection: Qt.RightToLeft
                                    width: parent.width
                                    spacing: Screen.width*0.004166 //8
                                    MyButton{
                                        widthButton:Screen.width*0.075 //144
                                        heightButton: Screen.height*0.0444 //48
                                        textButton : "انتقال لاگ‌ها"
                                        fontPointSize : Screen.width*0.00729 //14
                                        onBtnClicked :{
                                            logFileDialog.open()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            Component{
                id: cameraShooting
                Column{
                    width: idStackView.width-Screen.width*0.01875//36
                    height: idStackView.height-Screen.height*0.02222 //24
                    padding: Screen.height*0.0111 //12
                    rightPadding: Screen.width*0.0125 //24
                    spacing: Screen.height*0.02222 //24
                    Component.onCompleted: {
                        var homming = DatabaseHandler.getHomingCalibration(projectName)
                        var hommingJson = JSON.parse(homming);
                        xHomingTextField.text = hommingJson.xHoming
                        yHomingTextField.text = hommingJson.yHoming
                        zHomingTextField.text = hommingJson.zHoming
                        sHomingTextField.text = hommingJson.sHoming

                        var minLimitation = DatabaseHandler.getMinlimitationsCalibration(projectName)
                        var minLimitationJson = JSON.parse(minLimitation);
                        idLimitStartX.text = minLimitationJson.xMin
                        idLimitStartY.text = minLimitationJson.yMin
                        idLimitStartZ.text = minLimitationJson.zMin
                        idLimitStartS.text = minLimitationJson.sMin
                        idLimitStartVoltage.text = minLimitationJson.volMin
                        idLimitStartCurrent.text = minLimitationJson.curMin

                        var maxLimitation = DatabaseHandler.getMaxlimitationsCalibration(projectName)
                        var maxLimitationJson = JSON.parse(maxLimitation);
                        idLimitEndX.text = maxLimitationJson.xMax
                        idLimitEndY.text = maxLimitationJson.yMax
                        idLimitEndZ.text = maxLimitationJson.zMax
                        idLimitEndS.text = maxLimitationJson.sMax
                        idLimitEndVoltage.text = maxLimitationJson.volMax
                        idLimitEndCurrent.text = maxLimitationJson.curMax
                    }
                    Column{
                        width: parent.width
                        spacing: Screen.height*0.0074 //8
                        Row{
                            layoutDirection: Qt.RightToLeft
                            width: parent.width
                            spacing: Screen.width*0.00625 //12
                            MyIcon {
                                sizeIcon: Screen.width*0.0125 //24
                                sourceIcon: "qrc:/icons/camera.svg"
                                colorIcon: MyStyle.colorText
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: "تنظیمات دوربین"
                                font.pointSize: Screen.width*0.00729 //14
                                font.styleName: "Medium"
                                color: MyStyle.colorText
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                        Row{
                            layoutDirection: Qt.RightToLeft
                            width: parent.width
                            Text {
                                text: "در این قسمت آدرس دوربین تنظیم می شود."
                                font.pointSize: Screen.width*0.00625 //12
                                color: MyStyle.colorText
                            }
                        }
                        Row{
                            layoutDirection: Qt.RightToLeft
                            width: parent.width
                            spacing: Screen.width*0.004166 //8
                            MyTextField{
                                id:camerauri
                                height: Screen.height*0.0444 //48
                                width: parent.width-Screen.width*0.05208 //100
                                Component.onCompleted: {
                                    text = DatabaseHandler.getCameraUri()
                                    if(!text) ArmanClass.notify("Error","خطای بازیابی تنظیمات دوربین(کد خطا: ۲۲۲)")
                                }
                            }
                            MyButton{
                                widthButton:Screen.width*0.04791 //92
                                heightButton: Screen.height*0.0444 //48
                                textButton : "ثبت"
                                fontPointSize : Screen.width*0.00729 //14
                                onBtnClicked :{
                                    if(VisibleImageProvider.setCameraUri(camerauri.text) === false){
                                        ArmanClass.notify("success", "تنظیمات دوربین با موفقیت انجام شد")
                                        let errorcode=DatabaseHandler.setCameraUri(camerauri.text)
                                        console.log(errorcode)
                                        if(errorcode) ArmanClass.notify("Error","خطای ذخیره تنظیمات دوربین(کد خطا: ۲۲۱)")
                                        else popupChangeIPCameraURI.open()
                                    }
                                    else{
                                        ArmanClass.notify("Error", "مقادیر ورودی را چک نمایید، تنظیمات دوربین انجام نشد")
                                    }
                                }
                            }
                        }
                    }

                    Rectangle{//Divider
                        width: parent.width - Screen.width*0.01666 //32
                        height: 1 + Screen.height*0.000925 //1
                        color: MyStyle.colorPrimaryLight
                        opacity: 0.2
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Column{
                        width: parent.width
                        spacing: Screen.height*0.0074 //8
                        Row{
                            layoutDirection: Qt.RightToLeft
                            width: parent.width
                            spacing: Screen.width*0.00625 //12
                            MyIcon {
                                sizeIcon: Screen.width*0.0125 //24
                                sourceIcon: "qrc:/icons/camera.svg"
                                colorIcon: MyStyle.colorText
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: "تنظیمات آشکارساز"
                                font.pointSize: Screen.width*0.00729 //14
                                font.styleName: "Medium"
                                color: MyStyle.colorText
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                        Row{
                            layoutDirection: Qt.RightToLeft
                            width: parent.width
                            Text {
                                text: "در این قسمت نوع آشکارساز مشخص می‌شود."
                                font.pointSize: Screen.width*0.00625 //12
                                color: MyStyle.colorText
                            }
                        }
                        Row {
                            layoutDirection: Qt.LeftToRight
                            id:detectortype

                            function getDetectorTypeCalibration(type , binding){
                                let result = DatabaseHandler.getDetectorTypeCalibration()
                                if(result===-1){
                                    ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۴)")
                                    return
                                }
                                var dector = JSON.parse(result)
                                if (type) {
                                    return dector.type
                                } else if (binding) {
                                    return dector.binning
                                }
                            }

                            RadioButton {
                                text: qsTr("RJ45")
                                checked: (detectortype.getDetectorTypeCalibration(true , false)==="RJ45")
                                onClicked: {
                                    let result=DatabaseHandler.updateDetectorTypeCalibration("RJ45" , 0)
                                    if(result===-1)
                                        ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۳)")
                                }

                            }
                            RadioButton {
                                text: qsTr("USB")
                                checked: (detectortype.getDetectorTypeCalibration(true , false)==="USB")
                                onClicked: {
                                    let result=DatabaseHandler.updateDetectorTypeCalibration("USB" , 0)
                                    if(result===-1)
                                        ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۳)")
                                }
                            }
                        }

                        Row{
                            layoutDirection: Qt.RightToLeft
                            width: parent.width
                            Text {
                                text: "در این قسمت مقدار بایند آشکار ساز مشخص می‌شود."
                                font.pointSize: Screen.width*0.00625 //12
                                color: MyStyle.colorText
                            }
                        }
                        Row {
                            layoutDirection: Qt.LeftToRight
                            RadioButton {
                                text: qsTr("1")
                                checked: (detectortype.getDetectorTypeCalibration(false , true)=== 1)
                                onClicked: {
                                    let result=DatabaseHandler.updateDetectorTypeCalibration("" , 1)
                                    if(result===-1)
                                        ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۳)")
                                    RealtimeImageProvider.setDetectorBinning(1)
                                }

                            }
                            RadioButton {
                                text: qsTr("2")
                                checked: (detectortype.getDetectorTypeCalibration(false , true)=== 2)
                                onClicked: {
                                    let result=DatabaseHandler.updateDetectorTypeCalibration("" , 2)
                                    if(result===-1)
                                        ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۳)")
                                    RealtimeImageProvider.setDetectorBinning(2)
                                }
                            }
                            RadioButton {
                                text: qsTr("3")
                                checked: (detectortype.getDetectorTypeCalibration(false , true)=== 3)
                                onClicked: {
                                    let result=DatabaseHandler.updateDetectorTypeCalibration("" , 3)
                                    if(result===-1)
                                        ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۳)")
                                    RealtimeImageProvider.setDetectorBinning(3)
                                }
                            }
                            RadioButton {
                                text: qsTr("4")
                                checked: (detectortype.getDetectorTypeCalibration(false , true)=== 4)
                                onClicked: {
                                    let result=DatabaseHandler.updateDetectorTypeCalibration("" , 4)
                                    if(result===-1)
                                        ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۳)")
                                    RealtimeImageProvider.setDetectorBinning(4)
                                }
                            }
                        }
                    }

                    Rectangle{//Divider
                        width: parent.width - Screen.width*0.01666 //32
                        height: 1 + Screen.height*0.000925 //1
                        color: MyStyle.colorPrimaryLight
                        opacity: 0.2
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                    Column{
                        width: parent.width
                        spacing: Screen.height*0.0074 //8
                        Row{
                            layoutDirection: Qt.RightToLeft
                            width: parent.width
                            spacing: Screen.width*0.00625 //12
                            MyIcon {
                                sizeIcon: Screen.width*0.0125 //24
                                sourceIcon: "qrc:/icons/camera.svg"
                                colorIcon: MyStyle.colorText
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: "تنظیمات عکسبرداری"
                                font.pointSize: Screen.width*0.00729 //14
                                font.styleName: "Medium"
                                color: MyStyle.colorText
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                        Row{
                            layoutDirection: Qt.RightToLeft
                            width: parent.width
                            Text {
                                text: "در این قسمت تنظیمات عکسبرداری انجام می‌شود."
                                font.pointSize: Screen.width*0.00625 //12
                                color: MyStyle.colorText
                            }
                        }
                        Row{
                            layoutDirection: Qt.RightToLeft
                            width: parent.width
                            Column{
                                width: parent.width/3
                                spacing: Screen.height*0.01481 //16
                                Text {
                                    text: "محدوده جابجایی"
                                    font.pointSize: Screen.width*0.00625 //12
                                    font.styleName: "Medium"
                                    color: MyStyle.colorText
                                    anchors.right: parent.right
                                }
                                Row{
                                    id : axicX
                                    width: parent.width
                                    layoutDirection: Qt.RightToLeft
                                    spacing: Screen.width*0.004166 //8
                                    visible: (projectName === "DESKX" || projectName === "NM") ? false : true
                                    Rectangle{
                                        width: Screen.width*0.07708 //148
                                        height: Screen.height*0.0333 //36
                                        color: "transparent"
                                        Text {
                                            text: "محور X:"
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
                                    id : axicY
                                    width: parent.width
                                    layoutDirection: Qt.RightToLeft
                                    spacing: Screen.width*0.004166 //8
                                    visible: (projectName === "DESKX" || projectName === "NM") ? false : true
                                    Rectangle{
                                        width: Screen.width*0.07708 //148
                                        height: Screen.height*0.0333 //36
                                        color: "transparent"
                                        Text {
                                            text: "محور Y:"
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
                                    id : axicZ
                                    visible: (projectName === "P104" || projectName === "P103" || projectName === "P103m")? false : ((projectName === "P102" || projectName === "MiniCt" || projectName === "DESKX") ? true : false)
                                    width: parent.width
                                    layoutDirection: Qt.RightToLeft
                                    spacing: Screen.width*0.004166 //8
                                    Rectangle{
                                        width: Screen.width*0.07708 //148
                                        height: Screen.height*0.0333 //36
                                        color: "transparent"
                                        Text {
                                            text: "محور Z:"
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
                                        id: idLimitStartZ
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
                                        id: idLimitEndZ
                                        width: Screen.width*0.05 //96
                                        height: Screen.height*0.0333 //36
                                        anchors.verticalCenter: parent.verticalCenter
                                        validator: RegExpValidator { regExp: /[0-9]+/ }
                                    }
                                }
                                Row{
                                    id : axicS
                                    visible: (projectName === "P104" || projectName === "P103" || projectName === "P103m" || projectName === "P102") ? false : ((projectName === "MiniCt") ? true : false)
                                    width: parent.width
                                    layoutDirection: Qt.RightToLeft
                                    spacing: Screen.width*0.004166 //8
                                    Rectangle{
                                        width: Screen.width*0.07708 //148
                                        height: Screen.height*0.0333 //36
                                        color: "transparent"
                                        Text {
                                            text: "محور S:"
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
                                        id: idLimitStartS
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
                                        id: idLimitEndS
                                        width: Screen.width*0.05 //96
                                        height: Screen.height*0.0333 //36
                                        anchors.verticalCenter: parent.verticalCenter
                                        validator: RegExpValidator { regExp: /[0-9]+/ }
                                    }
                                }

                            }
                            Column{
                                width: parent.width/3
                                spacing: Screen.height*0.01481 //16
                                Text {
                                    text: "محدوده مولد"
                                    font.pointSize: Screen.width*0.00625 //12
                                    font.styleName: "Medium"
                                    color: MyStyle.colorText
                                    anchors.right: parent.right
                                }
                                Row{
                                    width: parent.width
                                    layoutDirection: Qt.RightToLeft
                                    spacing: Screen.width*0.004166 //8
                                    Rectangle{
                                        width: Screen.width*0.07708 //148
                                        height: Screen.height*0.0333 //36
                                        color: "transparent"
                                        Text {
                                            text: "  ولتاژ:"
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
                                        width: Screen.width*0.07708 //148
                                        height: Screen.height*0.0333 //36
                                        color: "transparent"
                                        Text {
                                            text: "  جریان:"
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
                                    MyButton{
                                        widthButton: Screen.height*0.0666 //72
                                        heightButton: Screen.height*0.0333 //36
                                        textButton : "ثبت"
                                        onBtnClicked: {
                                            if (idLimitStartX.text === "" || idLimitStartY.text === "" ||
                                                    idLimitStartZ.text === "" || idLimitStartS.text === "" ||
                                                    idLimitStartVoltage.text === "" || idLimitStartCurrent.text === "" ){
                                                ArmanClass.notify("Warning" , "ابتدا تمامی بخش هارا پر کرده سپس کلید ثبت را بزنید.")
                                                return
                                            } else {
                                                DatabaseHandler.updateMinlimitationsCalibration(projectName ,idLimitStartX.text , idLimitStartY.text ,
                                                                                                idLimitStartZ.text , idLimitStartS.text , 0 , 0 , 0,
                                                                                                idLimitStartVoltage.text , idLimitStartCurrent.text)
                                            }
                                            if (idLimitEndX.text === "" || idLimitEndY.text === "" ||
                                                    idLimitEndZ.text === "" || idLimitEndS.text === "" ||
                                                    idLimitEndVoltage.text === "" || idLimitEndCurrent.text === "" ){
                                                ArmanClass.notify("Warning" , "ابتدا تمامی بخش هارا پر کرده سپس کلید ثبت را بزنید.")
                                                return
                                            } else {
                                                DatabaseHandler.updateMaxlimitationsCalibration(projectName ,idLimitEndX.text , idLimitEndY.text ,
                                                                                                idLimitEndZ.text , idLimitEndS.text , 1000 , 1000 , 1000 ,
                                                                                                idLimitEndVoltage.text , idLimitEndCurrent.text)
                                            }
                                            ArmanClass.notify("Success" , "تغیرات ثبت شد.")
                                        }
                                    }
                                }
                            }
                        }
                    }
                    Rectangle{//Divider
                        width: parent.width - Screen.width*0.01666 //32
                        height: 1 + Screen.height*0.000925 //1
                        color: MyStyle.colorPrimaryLight
                        opacity: 0.2
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                    Row{
                        layoutDirection: Qt.RightToLeft
                        width: parent.width
                        spacing: Screen.width*0.00625 //12
                        MyIcon {
                            sizeIcon: Screen.width*0.0125 //24
                            sourceIcon: "qrc:/icons/camera.svg"
                            colorIcon: MyStyle.colorText
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: "تنظیمات هومینگ"
                            font.pointSize: Screen.width*0.00729 //14
                            font.styleName: "Medium"
                            color: MyStyle.colorText
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    Row{
                        layoutDirection: Qt.RightToLeft
                        width: parent.width
                        Text {
                            text: "در این قسمت تنظیمات هومینگ انجام می‌شود."
                            font.pointSize: Screen.width*0.00625 //12
                            color: MyStyle.colorText
                        }
                    }
                    Row{
                        layoutDirection: Qt.RightToLeft
                        width: parent.width
                        spacing: Screen.height*0.01481 //16
                        Row{
                            id: xhoming
                            visible: (projectName === "DESKX" || projectName === "NM") ? false : true
                            MyTextField{
                                id : xHomingTextField
                                width: Screen.width*0.05 //96
                                height: Screen.height*0.0333 //36
                                anchors.verticalCenter: parent.verticalCenter
                                validator: RegExpValidator { regExp: /[0-9]+/ }
                            }
                            Text {
                                text: " : X"
                                font.pointSize: Screen.width*0.009375 //18
                                color: MyStyle.colorText
                            }
                        }
                        Row{
                            id: yhoming
                            visible: (projectName === "DESKX" || projectName === "NM") ? false : true
                            MyTextField{
                                id : yHomingTextField
                                width: Screen.width*0.05 //96
                                height: Screen.height*0.0333 //36
                                anchors.verticalCenter: parent.verticalCenter
                                validator: RegExpValidator { regExp: /[0-9]+/ }
                            }
                            Text {
                                text: " : Y"
                                font.pointSize: Screen.width*0.009375 //18
                                color: MyStyle.colorText
                            }
                        }
                        Row{
                            id: zhoming
                            visible : (projectName === "P104" || projectName === "P103" || projectName === "P103m")? false : ((projectName === "P102" || projectName === "MiniCt" || projectName === "DESKX") ? true : false)
                            MyTextField{
                                id : zHomingTextField
                                width: Screen.width*0.05 //96
                                height: Screen.height*0.0333 //36
                                anchors.verticalCenter: parent.verticalCenter
                                validator: RegExpValidator { regExp: /[0-9]+/ }
                            }
                            Text {
                                text: " : Z"
                                font.pointSize: Screen.width*0.009375 //18
                                color: MyStyle.colorText
                            }
                        }
                        Row{
                            id: shoming
                            visible:(projectName === "P104" || projectName === "P103" || projectName === "P103m" || projectName === "P102") ? false : ((projectName === "MiniCt") ? true : false)
                            MyTextField{
                                id : sHomingTextField
                                width: Screen.width*0.05 //96
                                height: Screen.height*0.0333 //36
                                anchors.verticalCenter: parent.verticalCenter
                                validator: RegExpValidator { regExp: /[0-9]+/ }
                            }
                            Text {
                                text: " : S"
                                font.pointSize: Screen.width*0.009375 //18
                                color: MyStyle.colorText
                            }
                        }
                        Row{
                            width: parent.width
                            layoutDirection: Qt.RightToLeft
                            spacing: Screen.width*0.004166 //8
                            visible: (projectName === "DESKX" || projectName === "NM") ? false : true
                            MyButton{
                                widthButton: Screen.height*0.0666 //72
                                heightButton: Screen.height*0.0333 //36
                                textButton : "ثبت"
                                onBtnClicked: {
                                    let minLimitation = DatabaseHandler.getMinlimitationsCalibration(projectName)
                                    let minLimitationJson = JSON.parse(minLimitation);
                                    let maxLimitation = DatabaseHandler.getMaxlimitationsCalibration(projectName)
                                    let maxLimitationJson = JSON.parse(maxLimitation);

                                    if (xHomingTextField.text === "" || yHomingTextField.text === "" ||
                                            zHomingTextField.text === "" || sHomingTextField.text === ""  ){
                                        ArmanClass.notify("Error" , "ابتدا تمامی بخش هارا پر کرده سپس کلید ثبت را بزنید.")
                                        return
                                    } else if (maxLimitationJson.xMax > idLimitEndX.text || xHomingTextField.text < minLimitationJson.xMin ||
                                               maxLimitationJson.yMax > idLimitEndY.text || yHomingTextField.text < minLimitationJson.yMin ||
                                               maxLimitationJson.zMax > idLimitEndZ.text || zHomingTextField.text < minLimitationJson.zMin ||
                                               maxLimitationJson.sMax > idLimitEndS.text || sHomingTextField.text < minLimitationJson.sMin ){
                                        ArmanClass.notify("Warning" , "مقادیر مربوط به هومینگ باید بیشتر از کمینه مقدار و کمتر از بیشنه مقدار هر در محور باشد.")
                                        return
                                    } else {
                                        DatabaseHandler.updateHomingCalibration(projectName , xHomingTextField.text , yHomingTextField.text ,
                                                                                zHomingTextField.text , sHomingTextField.text ,0,0,0)
                                    }
                                    ArmanClass.notify("Success" , "تغیرات ثبت شد.")
                                }
                            }
                        }
                    }
                }
            }
            Component{
                id: calibration

                Row{
                    layoutDirection: Qt.RightToLeft
                    width: idStackView.width-16
                    height: Screen.height*0.13703 //148
                    spacing: Screen.width*0.00833 //16
                    Rectangle{
                        width: parent.width
                        height: parent.height
                        color: MyStyle.colorBackground
                        radius: Screen.width*0.004166 //8
                        Column{
                            width: parent.width-Screen.width*0.01875//36
                            height: parent.height-Screen.height*0.02222 //24
                            padding: Screen.height*0.0111 //12
                            rightPadding: Screen.width*0.0125 //24
                            spacing: Screen.height*0.0111 //12
                            Column{
                                width: parent.width
                                spacing: Screen.height*0.0074 //8
                                Row{
                                    layoutDirection: Qt.RightToLeft
                                    width: parent.width
                                    spacing: Screen.width*0.00625 //12
                                    MyIcon {
                                        sizeIcon: Screen.width*0.0125 //24
                                        sourceIcon: "qrc:/icons/calibration.svg"
                                        colorIcon: MyStyle.colorText
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Text {
                                        text: "کالیبریشن"
                                        font.pointSize: Screen.width*0.00833 //16
                                        font.styleName: "Bold"
                                        color: MyStyle.colorText
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                                Row{
                                    layoutDirection: Qt.RightToLeft
                                    width: parent.width
                                    Text {
                                        text: "در این قسمت تنظیمات کالیبریشن را انجام می دهید."
                                        font.pointSize: Screen.width*0.00625 //12
                                        color: MyStyle.colorText
                                    }
                                }
                                Row{
                                    layoutDirection: Qt.RightToLeft
                                    width: parent.width
                                    spacing: Screen.width*0.004166 //8
                                    MyButton{
                                        widthButton:Screen.width*0.06458 //124
                                        heightButton: Screen.height*0.0444 //48
                                        textButton : "کالیبریشن"
                                        fontPointSize : Screen.width*0.00729 //14
                                        onBtnClicked:{
                                            btnCalibrationClicked()
                                            RealtimeImageProvider.setCalibrationMode(true)
                                        }
                                    }
                                    MyButton{
                                        widthButton:Screen.width*0.06458 //124
                                        heightButton: Screen.height*0.0444 //48
                                        textButton : "ریست کردن"
                                        fontPointSize : Screen.width*0.00729 //14
                                        onBtnClicked:{
                                            popupResetCalibrtion.open()
                                        }
                                    }
                                }
                            }
                            Rectangle{//Divider
                                width: parent.width - Screen.width*0.01666 //32
                                height: 1 + Screen.height*0.000925 //1
                                color: MyStyle.colorPrimaryLight
                                opacity: 0.2
                                anchors.horizontalCenter: parent.horizontalCenter
                            }
                            Row{
                                visible: (projectName1 === "OD") ? false : true
                                layoutDirection: Qt.RightToLeft
                                width: parent.width
                                spacing: Screen.width*0.00625 //12
                                MyIcon {
                                    sizeIcon: Screen.width*0.0125 //24
                                    sourceIcon: "qrc:/icons/calibration.svg"
                                    colorIcon: MyStyle.colorText
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Text {
                                    text: "ارتباط سریال"
                                    font.pointSize: Screen.width*0.00833 //16
                                    font.styleName: "Bold"
                                    color: MyStyle.colorText
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                            Row{
                                visible: (projectName1 === "OD") ? false : true
                                layoutDirection: Qt.RightToLeft
                                width: parent.width
                                Text {
                                    text: "در این قسمت تنظیمات سریال کابل های امگا را انجام می دهید."
                                    font.pointSize: Screen.width*0.00625 //12
                                    color: MyStyle.colorText
                                }
                            }

                            Row{
                                visible: (projectName1 === "OD") ? false : true
                                layoutDirection: Qt.LeftToRight
                                width: parent.width
                                height: Screen.height*0.07407 //80
                                Text {
                                    text: "Id Product : "
                                    font.pointSize: Screen.width*0.00833 //16
                                    font.styleName: "Bold"
                                    color: MyStyle.colorText
                                }
                                ComboBox{
                                    id: idProductCombo
                                    width: parent.width*0.15
                                    font.pointSize: Screen.width*0.00625 //12
                                    textRole: "key"
                                    valueRole: "value"
                                    model: ListModel {
                                        id: listModelIdProduct
                                        ListElement {key : "23c3" ; value :"n19A322" }
                                        ListElement {key : "23a3" ; value :"b11A920" }
                                    }
                                    onActivated:{
                                        var statesValues = []
                                        statesValues = ArmanClass.getSerials(idProductCombo.currentValue)
                                        textSerial1 = (statesValues[0] === "\nBus" || statesValues[0] === "") ? "****" + idProductCombo.currentValue : statesValues[0]
                                        textSerial2 = (statesValues[1] === "\nBus" || statesValues[1] === "") ? "****" + idProductCombo.currentValue : statesValues[1]
                                    }
                                }
                            }
                            Row{
                                visible: (projectName1 === "OD") ? false : true
                                layoutDirection: Qt.LeftToRight
                                width: parent.width
                                spacing: Screen.width*0.140
                                Column{
                                    spacing: Screen.height*0.01481 //16
                                    Row{
                                        Text {
                                            text: "Serial 1 : "
                                            font.pointSize: Screen.width*0.00833 //16
                                            font.styleName: "Bold"
                                            color: MyStyle.colorText
                                        }
                                        Text {
                                            id : serial1
                                            text : textSerial1
                                            font.pointSize: Screen.width*0.00833 //16
                                            font.styleName: "Bold"
                                            color: MyStyle.colorText
                                        }
                                    }
                                    Row{
                                        spacing: Screen.height*0.01481 //16
                                        Text {
                                            text: "GCU : "
                                            font.pointSize: Screen.width*0.00833*2 //32
                                            font.styleName: "Bold"
                                            color: MyStyle.colorText
                                        }
                                        MyTextField{
                                            id : serial1_textfield
                                            width: Screen.width*0.06458*0.5 //62
                                            height: Screen.height*0.0333 //36
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                        Text {
                                            text: idProductCombo.currentValue
                                            font.pointSize: Screen.width*0.00833*2 //32
                                            font.styleName: "Bold"
                                            color: MyStyle.colorText
                                        }
                                        MyButton{
                                            widthButton:Screen.width*0.06458 //124
                                            heightButton: Screen.height*0.0444 //48
                                            textButton : "ثبت"
                                            onBtnClicked: {
                                                if (serial1_textfield.text !== "") {
                                                    ArmanClass.setSerial(serial1_textfield.text , "gcu" , idProductCombo.currentValue)
                                                    ArmanClass.notify("Success" , "سریال ثبت شد.")
                                                } else {
                                                    ArmanClass.notify("Warning" , "ابتدا بخش مربوط به سریال را پر کنید.")
                                                }
                                            }
                                        }
                                        MyButton{
                                            widthButton:Screen.width*0.06458 //124
                                            heightButton: Screen.height*0.0444 //48
                                            textButton : "وضعیت"
                                            onBtnClicked: {
                                                gcu_status = ArmanClass.serialStatus("gcu")
                                            }
                                        }
                                    }
                                    Row{
                                        Text{
                                            text : gcu_status
                                            width: Screen.width*0.2083 //400
                                            height: Screen.height*0.37037 //400
                                            color: MyStyle.colorText
                                            font.pointSize: Screen.width*0.004166 //8
                                        }
                                    }
                                }
                                Column{
                                    spacing: Screen.height*0.01481 //16
                                    Row{
                                        Text {
                                            text: "Serial 2 : "
                                            font.pointSize: Screen.width*0.00833 //16
                                            font.styleName: "Bold"
                                            color: MyStyle.colorText
                                        }
                                        Text {
                                            id : serial2
                                            text : textSerial2
                                            font.pointSize: Screen.width*0.00833 //16
                                            font.styleName: "Bold"
                                            color: MyStyle.colorText
                                        }
                                    }
                                    Row{
                                        spacing: Screen.height*0.01481 //16
                                        Text {
                                            text: "CCU : "
                                            font.pointSize: Screen.width*0.00833*2 //32
                                            font.styleName: "Bold"
                                            color: MyStyle.colorText
                                        }
                                        MyTextField{
                                            id : serial2_textfield
                                            width: Screen.width*0.06458*0.5 //62
                                            height: Screen.height*0.0333 //36
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                        Text {
                                            text: idProductCombo.currentValue
                                            font.pointSize: Screen.width*0.00833*2 //32
                                            font.styleName: "Bold"
                                            color: MyStyle.colorText
                                        }
                                        MyButton{
                                            widthButton:Screen.width*0.06458 //124
                                            heightButton: Screen.height*0.0444 //48
                                            textButton : "ثبت"
                                            onBtnClicked: {
                                                if (serial2_textfield.text !== "") {
                                                    ArmanClass.setSerial(serial2_textfield.text , "ccu" , idProductCombo.currentValue)
                                                    ArmanClass.notify("Success" , "سریال ثبت شد.")
                                                } else {
                                                    ArmanClass.notify("Warning" , "ابتدا بخش مربوط به سریال را پر کنید.")
                                                }
                                            }
                                        }
                                        MyButton{
                                            widthButton:Screen.width*0.06458 //124
                                            heightButton: Screen.height*0.0444 //48
                                            textButton : "وضعیت"
                                            onBtnClicked: {
                                                ccu_status = ArmanClass.serialStatus("ccu")
                                            }
                                        }
                                    }
                                    Row{
                                        Text{
                                            text : ccu_status
                                            width: Screen.width*0.2083 //400
                                            height: Screen.height*0.37037 //400
                                            color: MyStyle.colorText
                                            font.pointSize: Screen.width*0.004166 //8
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            Component{
                id: roles

                Column{
                    id: roles_section
                    property int role_id
                    property int numberPage: roleGetPagesCount()
                    property int currentPage: 1
                    function getaccessnames(access){
                        var result=[]
                        var finaltext
                        var count=0
                        if((access>>access_dashboard_view)%2==1) result[count++]="داشبورد(مشاهده)"
                        if((access>>access_user_view)%2==1) result[count++]="کاربران(مشاهده"
                        if((access>>access_user_add)%2==1) result[count-1]+="،افزودن"
                        if((access>>access_user_edit)%2==1) result[count-1]+="،ویرایش"
                        if((access>>access_user_del)%2==1) result[count-1]+="،حذف"
                        if((access>>access_user_view)%2==1) result[count-1]+=")"
                        if((access>>access_project_view)%2==1) result[count++]="پروژه‌ها(مشاهده"
                        if((access>>access_project_add)%2==1) result[count-1]+="،افزودن"
                        if((access>>access_project_edit)%2==1) result[count-1]+="،ویرایش"
                        if((access>>access_project_del)%2==1) result[count-1]+="،حذف"
                        if((access>>access_project_gallery)%2==1) result[count-1]+="،گالری"
                        if((access>>access_project_imaging)%2==1) result[count-1]+="،عکسبرداری"
                        if((access>>access_project_view)%2==1) result[count-1]+=")"
                        if((access>>access_customer_view)%2==1) result[count++]="مشتریان(مشاهده"
                        if((access>>access_customer_add)%2==1) result[count-1]+="،افزودن"
                        if((access>>access_customer_edit)%2==1) result[count-1]+="،ویرایش"
                        if((access>>access_customer_del)%2==1) result[count-1]+="،حذف"
                        if((access>>access_customer_view)%2==1) result[count-1]+=")"
                        if((access>>access_settings_view)%2==1) result[count++]="تنظیمات(مشاهده"
                        if((access>>access_roles)%2==1) result[count-1]+="،نقش‌ها"
                        if((access>>access_calibration)%2==1) result[count-1]+="،کالیبریشن"
                        if((access>>access_log)%2==1) result[count-1]+="،لاگ‌ها"
                        if((access>>access_camera)%2==1) result[count-1]+="،دوربین"
                        if((access>>access_settings_view)%2==1) result[count-1]+=")"
                        for(var i=0;i<count;i++)
                            if(i==0) finaltext=result[i]
                            else if(i%2==0) finaltext+="\n"+result[i]
                            else finaltext+=", "+result[i]
                        return finaltext
                    }
                    width: idStackView.width-Screen.width*0.00833 //16
                    height: idStackView.height
                    spacing: Screen.height*0.0074 //8

                    function roleGetPagesCount(){
                        let n=DatabaseHandler.roleGetPagesCount()
                        if(n===-1){
                            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۶)")
                            return 1;
                        }
                        return n;
                    }

                    PopupAddRole{
                        id: popupaddrole
                        onBtnBackClicked: {
                            roletable.updatelist()
                            close()
                        }
                    }

                    PopupEditeRole{
                        id: popupediterole
                        onBtnBackClicked: {
                            roletable.updatelist()
                            close()
                        }
                    }

                    AlertPopupWithAction{
                        id: popupDeleteRole
                        property int index
                        anchors.centerIn: parent
                        width: Screen.width/6
                        height: Screen.height/6
                        modal: true
                        focus: true
                        textAlert: "آیا از حذف نقش موردنظر مطمئن هستید؟"
                        onOkBtnClicked:{
                            let errorcode=DatabaseHandler.deleteRole(index)
                            if(errorcode===-3) ArmanClass.notify("Error", "این نقش در حال استفاده است!")
                            else if(errorcode===-2) ArmanClass.notify("Error", "حداقل یک نقش باید موجود باشد!")
                            else if(errorcode===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۷)")
                            else{
                                ArmanClass.notify("Success","حذف نقش با موفقیت انجام شد!")
                                roletable.updatelist()
                            }
                            close();
                        }
                    }

                    MyButton{
                        textButton: "افزودن نقش"
                        direction: "RTL"
                        sourceIcon: "qrc:/icons/plus.svg"
                        widthButton: Screen.width*0.0625 //120
                        heightButton: Screen.height*0.03888 //42
                        bgColorButton : MyStyle.colorPrimary
                        fontPointSize: Screen.width*0.00625 //12
                        onBtnClicked: {
                            popupaddrole.open()
                        }
                    }
                    Rectangle{
                        id:bgTable
                        LayoutMirroring.enabled: true
                        LayoutMirroring.childrenInherit: true
                        width: parent.width
                        height: Screen.height*0.6296 /*680*/ - 64*(Screen.height*0.00925 /*10*/-list.count)
                        color: MyStyle.colorBackground
                        radius: Screen.width*0.004166 //8

                        C1.TableView {
                            id:roletable
                            anchors.fill: parent
                            verticalScrollBarPolicy : Qt.ScrollBarAlwaysOff
                            backgroundVisible: false
                            rowDelegate: Rectangle {
                                height: Screen.height*0.05925 //64
                                color:
                                    if (MyStyle.colorStyle === "1" || MyStyle.colorStyle === "2") model.index % 2 == 0 ? MyStyle.colorBackground : MyStyle.colorBackgroundTable
                                    else if (MyStyle.colorStyle === "3" || MyStyle.colorStyle === "4") model.index % 2 == 0 ?" white": MyStyle.colorBackgroundTable
                                Rectangle{
                                    height: 1 + Screen.height*0.000925 //1
                                    opacity: 0.3
                                    color: MyStyle.colorPrimaryLight
                                    anchors.bottom: parent.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: parent.width
                                }
                            }

                            itemDelegate: Item {
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: styleData.value
                                    font.pixelSize: Screen.width*0.00729 //14
                                    color: MyStyle.colorText
                                }
                            }
                            width : Screen.width*0.5208 //1000
                            height : Screen.height*0.9259 //1000
                            model : ListModel{
                                id:list

                            }

                            function updatelist(){
                                var roleslist= DatabaseHandler.rolePagination(roles_section.currentPage)
                                if(roleslist[0]===-1){
                                    ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۷)")
                                    return
                                }
                                list.clear()
                                for(var r in roleslist){
                                    let data = JSON.parse(roleslist[r]);
                                    list.append(data)
                                }
                            }

                            Component.onCompleted: {
                                updatelist()
                            }

                            contentHeader : Component{
                                Column{
                                    width: parent.width
                                    Rectangle{
                                        width: parent.width
                                        height: Screen.height*0.037 //40
                                        color: MyStyle.colorBackgroundTable
                                        Row{
                                            anchors.fill: parent
                                            Rectangle{
                                                width: Screen.width*0.04166 //80
                                                height: Screen.height*0.037 //40
                                                color: MyStyle.colorBackgroundTable
                                                Text {
                                                    anchors.centerIn: parent
                                                    font.styleName: "Medium"
                                                    font.pixelSize: Screen.width*0.00833 //16
                                                    text: "ردیف"
                                                    color: MyStyle.colorText
                                                }
                                            }

                                            Rectangle{
                                                width: [bgTable.width-Screen.width*0.04166/*80*/]/3
                                                height: Screen.height*0.037 //40
                                                color: MyStyle.colorBackgroundTable
                                                Text {
                                                    anchors.centerIn: parent
                                                    font.styleName: "Medium"
                                                    font.pixelSize: Screen.width*0.00833 //16
                                                    text: "نام نقش"
                                                    color: MyStyle.colorText
                                                }
                                                Rectangle{//Divider
                                                    width: 1 + Screen.width*0.00052 //1
                                                    height: parent.height-Screen.height*0.01481 //16
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    anchors.left: parent.left
                                                    color: "gray"
                                                }
                                            }

                                            Rectangle{
                                                width: [bgTable.width-Screen.width*0.04166/*80*/]/3
                                                height: Screen.height*0.037 //40
                                                color: MyStyle.colorBackgroundTable
                                                Text {
                                                    anchors.centerIn: parent
                                                    font.styleName: "Medium"
                                                    font.pixelSize: Screen.width*0.00833 //16
                                                    text: "دسترسی ها"
                                                    color: MyStyle.colorText
                                                }
                                                Rectangle{//Divider
                                                    width: 1 + Screen.width*0.00052 //1
                                                    height: parent.height-Screen.height*0.01481 //16
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    anchors.left: parent.left
                                                    color: "gray"
                                                }
                                            }

                                            Rectangle{
                                                width: [bgTable.width-Screen.width*0.04166/*80*/]/3
                                                height: Screen.height*0.037 //40
                                                color: MyStyle.colorBackgroundTable
                                                Text {
                                                    anchors.centerIn: parent
                                                    font.styleName: "Medium"
                                                    font.pixelSize: Screen.width*0.00833 //16
                                                    text: "عملیات"
                                                    color: MyStyle.colorText
                                                }
                                                Rectangle{//Divider
                                                    width: 1 +  Screen.width*0.00052 //1
                                                    height: parent.height-Screen.height*0.01481 //16
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    anchors.left: parent.left
                                                    color: "gray"
                                                }
                                            }

                                        }
                                    }
                                    Rectangle{
                                        width: parent.width
                                        color: "gray"
                                        height: 1 + Screen.height*0.000925 //1
                                    }
                                }
                            }

                            C1.TableViewColumn{
                                horizontalAlignment: Text.AlignHCenter
                                role: "number"
                                title: "ردیف"
                                width : Screen.width*0.04166 //80
                                delegate: Rectangle {
                                    implicitHeight: Screen.height*0.07407 //80
                                    implicitWidth: Screen.width*0.02083 //40
                                    color: "transparent"
                                    Text {
                                        text: (model.index+1)
                                        font.styleName: "Medium"
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.verticalCenter: parent.verticalCenter
                                        font.pointSize: Screen.width*0.00625 //12
                                        color: MyStyle.colorText
                                    }
                                }
                            }

                            C1.TableViewColumn{
                                horizontalAlignment: Text.AlignHCenter
                                role: "name"
                                title: "نام"
                                width : [bgTable.width-Screen.width*0.04166]/3

                            }

                            C1.TableViewColumn{
                                horizontalAlignment: Text.AlignHCenter
                                role: "access"
                                title: "دسترسی"
                                width : [bgTable.width-Screen.width*0.04166]/3
                                delegate: Rectangle {
                                    implicitHeight: Screen.height*0.07407 //80
                                    implicitWidth: Screen.width*0.02083 //40
                                    color: "transparent"
                                    Text {
                                        text: roles_section.getaccessnames(list.get(styleData.row).access)
                                        width : [bgTable.width-Screen.width*0.04166]/3
                                        horizontalAlignment: Text.AlignLeft
                                        anchors.verticalCenter: parent.verticalCenter
                                        LayoutMirroring.enabled: true
                                        clip:true
                                        font.styleName: "Medium"
                                        font.pointSize: Screen.width*0.005
                                        color: MyStyle.colorText
                                    }
                                }
                            }

                            C1.TableViewColumn{
                                horizontalAlignment: Text.AlignHCenter
                                role: "operation"
                                title: "عملیات"
                                width : [bgTable.width-Screen.width*0.04166]/3
                                delegate: Rectangle {
                                    implicitHeight: Screen.height*0.037 //40
                                    implicitWidth: Screen.width*0.02083 //40
                                    color: "transparent"
                                    Row{
                                        spacing: Screen.width*0.00625 //12
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        MyButton{
                                            textButton: "ویرایش"
                                            disableButton: list.get(styleData.row).name==="admin"
                                            direction: "LTR"
                                            sourceIcon: "qrc:/icons/edit-3.svg"
                                            widthButton: Screen.width*0.0625 //120
                                            heightButton: Screen.height*0.03888 //42
                                            //                                            bgColorButton : MyStyle.colorPrimary
                                            fontPointSize: Screen.width*0.00625 //12
                                            onBtnClicked: {
                                                popupediterole.index = list.get(styleData.row).id
                                                popupediterole.role=list.get(model.index)
                                                //                                                console.log("*** : "+ (parseInt(popupediterole.role["access"])>>1))
                                                popupediterole.open()
                                            }
                                        }
                                        MyButton{
                                            textButton: "حذف"
                                            disableButton: list.get(styleData.row).name==="admin"
                                            direction: "LTR"
                                            sourceIcon: "qrc:/icons/trash.svg"
                                            colorTextButton: disableButton?"gray":MyStyle.colorErorr
                                            widthButton: Screen.width*0.0625 //120
                                            heightButton: Screen.height*0.03888 //42
                                            fontPointSize: Screen.width*0.00625 //12
                                            bgColorButton: "transparent"
                                            borderColorButton: disableButton?"gray":MyStyle.colorErorr
                                            widthBorderButton: Screen.width*0.00104 //2
                                            hoverColorBorderButton : MyStyle.colorErorrLight
                                            hoverColorTextButton: MyStyle.colorErorrLight
                                            hoverColorBgButton: "transparent"
                                            onBtnClicked: {
                                                popupDeleteRole.index=list.get(styleData.row).id
                                                popupDeleteRole.open()
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    NumberPagePaginationTabel{
                        //                        anchors.top:bgTable.bottom
                        anchors.topMargin: Screen.height*0.04629 /*50*/ + (Screen.height*0.00925 /*10*/ - roles.length)*64
                        anchors.horizontalCenter: parent.horizontalCenter

                        currentPage: roles_section.currentPage
                        numberPage: roles_section.numberPage

                        onBtnFirstPageClicked: {
                            roles_section.currentPage = 1
                            roletable.updatelist()
                        }
                        onBtnBackCurrentPageClicked: {
                            roles_section.currentPage = roles_section.currentPage-1
                            roletable.updatelist()
                        }
                        onBtnNextCurrentPageClicked: {
                            roles_section.currentPage = roles_section.currentPage+1
                            roletable.updatelist()
                        }
                        onBtnLastPageClicked: {
                            roles_section.currentPage = roles_section.numberPage
                            roletable.updatelist()
                        }
                    }
                }
            }

            Column{
                id: idColumn
                width: parent.width
                height: parent.height-Screen.height*0.05185 //56
                spacing: Screen.height*0.01481 //16
                padding: Screen.height*0.0074 //8
                Row{
                    layoutDirection: Qt.RightToLeft
                    width: parent.width - 2*parent.padding
                    height: Screen.height*0.0444 //48
                    HorizontalSegmentControl{
                        isenabled: [(access>>access_roles)%2,(access>>access_calibration)%2,(access>>access_log)%2,(access>>access_camera)%2,1]
                        cellWidth: (parent.width-Screen.width*0.0125 /*24*/)/5
                        text: ["نقش ها" ,"کالیبریشین/ارتباط سریال" , "بروزرسانی/خروجی لاگ‌ها" , "تنظیمات دوربین/عکسبرداری" , "مشخصات سیستم/قالب" ]
                        value:[0,0,0,0,1]
                        anchors.centerIn: parent
                        onClicked:{
                            if (value[4] === 1) idStackView.replace(configSystem)
                            else if (value[3] === 1) idStackView.replace(cameraShooting)
                            else if (value[2] === 1) idStackView.replace(updateLog)
                            else if (value[1] === 1) {
                                var statesValues = []
                                statesValues = ArmanClass.getSerials("n19A322")
                                textSerial1 = (statesValues[0] === "\nBus" || statesValues[0] === "") ? "****n19A322" : statesValues[0]
                                textSerial2 = (statesValues[1] === "\nBus" || statesValues[1] === "") ? "****n19A322" : statesValues[1]
                                idStackView.replace(calibration)
                            }
                            else if (value[0] === 1) idStackView.replace(roles)
                        }
                    }
                }
                StackView{
                    id: idStackView
                    width: parent.width
                    height: parent.height-Screen.height*0.05925 //64
                    initialItem: configSystem
                }
            }
        }
    }
}
