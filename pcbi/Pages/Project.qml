import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.3
import QtQuick.Controls.Material 2.3
import QtQuick.Layouts 1.3
import QtCharts 2.15
import Qt.labs.folderlistmodel 2.15
import "qrc:/Component/Combination"
import "qrc:/Component/Base"
import "qrc:/"

Item {
    id:projectPage

    signal initialize()
    signal btnBackClicked()
    property int projectindex;
    property int userid;
    property string textNameProject
    property string ctimeProject
    property int widthRealTimeImage: Screen.height - Screen.height*0.0444 //48
    property int heightRealTimeImage: 0.86*Screen.height
    property int widthBoxDetail: 0.46*Screen.height - Screen.height*0.01851 /*208*/ - Screen.height*0.04629 /*50*/
    property int heightBoxDetail:  Screen.height - Screen.height*0.0111 //12
    property int widthBoxController: 0.46*Screen.height - Screen.height*0.01851 /*208*/ - Screen.height*0.04629 /*50*/
    property int heightBoxController:  Screen.height - Screen.height*0.06296 //68
    property int widthPhotosTaken: Screen.width-widthBoxController-widthBoxDetail-Screen.width*0.01875//36
    property int heightPhotosTaken:  0.14*Screen.height - Screen.height*0.01481 //16
    property var rootProject : FileHandler.getRootProject()
    property var thumbFormat : FileHandler.getThumbnailFormat()
    property var orgFormat : FileHandler.getOriginalFormat()
    property int counter: 0
    property int ro
    property int co
    property bool autocapture_started:false
    property string help_file_path:"file:///usr/share/amf/pcbi/p10x/"+ArmanClass.getPname().toLowerCase()+"/imaging.pdf"

    Component.onCompleted: {
        let projectname=DatabaseHandler.projectGetById(projectindex)
        if(projectname===-1)
                ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۱۳)")
        else {
            textNameProject=projectname.split(";")[1]
            ctimeProject=projectname.split(";")[3]
        }
        ArmanClass.changelaguage("us")
        CCUHandler.homing()
        RealtimeImageProvider.startCamera()
    }

    LoadingPopup{
        id: popupAutoShooting
        anchors.centerIn: parent
        modal: true
        focus: true
        haveCancelButton: true
        textAlert: "دستگاه در حال عکسبرداری می باشد."
        onCancelBtnClicked:{
            popupAutoShooting.close()
            CCUHandler.stopAutoCapture()
        }
    }
    AutomaticShootingPopup{
        id: popupAuto
        anchors.centerIn: parent
        onStartCapturing: function(xOffset, yOffset, objectWidth, objectHeight) {
            CCUHandler.startAutoCapture(xOffset, yOffset, objectWidth, objectHeight)
            popupAuto.close()
            idPopupLoadingAutomaticShooting.show(ro, co, projectindex)
        }

        Timer {
            id: t
        }

        function delay(delayTime, callback) {
            if(! autocapture_started){
                console.log("delay auto:" + delayTime )
                delayTime = delayTime + 5000
                autocapture_started = true
            }

            t.interval = delayTime
            t.repeat = false
            t.triggered.connect(callback)
            t.triggered.connect(function release () {
                t.triggered.disconnect(callback)
                t.triggered.disconnect(release)
            })
            t.start()
        }

        Connections {
            target: CCUHandler
            onSignalStitchStart: function (cols,rows) {
                ro = rows
                co = cols
            }
            onSignalStitchFaildToStart: function() {
                ArmanClass.notify("Error", "مقادیر وارد شده برای عکس برداری خودکار , نادرست میباشند , بهتر است از مقادیر اولیه استفاده کنید .");
            }

            onSignalStitchStop: function() {
                ArmanClass.notify("Info", "عملیات عکسبرداری خودکار توسط کاربر متوقف شد");
                popupAutoShooting.close()
                GCUHandler.stop()
                RealtimeImageProvider.stopCamera()
            }

            onSignalStitchDone: function() {
                // get date from handlers and providers
                let projectId = projectindex
                let exposure = RealtimeImageProvider.getExposure()
                let gain = RealtimeImageProvider.getGain();
                let voltage = GCUHandler.getVoltage()
                let current = GCUHandler.getCurrent()
                ArmanClass.notify("Success", "عملیات عکسبرداری خودکار با موفقیت انجام شد");
                popupAutoShooting.close()
                GCUHandler.stop()
                RealtimeImageProvider.stopCamera()
                idPopupLoadingAutomaticShooting.endAutoCapture(projectId, exposure, gain, voltage, current,userid)

            }
            onSignalTaskDone: function(x, y) {

                // get date from handlers and providers
                let projectId = projectindex
                let exposure = RealtimeImageProvider.getExposure()
                let gain = RealtimeImageProvider.getGain();
                let voltage = GCUHandler.getVoltage()
                let current = GCUHandler.getCurrent()
                var delay_between_tasks = 2*exposure/1000

                popupAuto.delay(delay_between_tasks, function() {

                    let filename = RealtimeImageProvider.captureNormal(projectId);

                    // if filename was empty, we must had an error in capturing
                    if (filename === "")
                    {
                        ArmanClass.notify("Error", "عملیات عکسبرداری دوربین ناموفق شد. لطفا مجدد امتحان فرمایید")
                        return
                    }
                    // QString Filename, int ProjectId, int Exposure,  int Gamma, int Volltage, int Current, int OrderX, int OrderY , bool is_edit
                    // note because of normal capturing we must set the order_x and order_y to -1
                    let errorcode = DatabaseHandler.insertProjectImage(filename, projectId, exposure, gain, voltage, current, x, y, 0,"",1,1,1,userid)
                    if(errorcode){
                        ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۰۰)")
                        return;
                    }
//                    let newProjectImage = DatabaseHandler.getProjectImageByFilename(filename)
//                    let jsonObject = JSON.parse(newProjectImage)
//                    RealtimeImageProvider.addNewImage(jsonObject.id)
                    idPopupLoadingAutomaticShooting.nextStep(filename)

                    // at last , call doTask to continue ccu moving
                    CCUHandler.doTask();
                })
            }
            onSignalTaskFailed: function(message) {
                ArmanClass.notify("Error", message);
            }
        }
    }

    VisibleImagePopup{
        id: popupVisible
        anchors.centerIn: parent
        onSaveImage :{
            let exposure = 0
            let gain = 0
            let voltage = 0
            let current = 0

            let errorcode = DatabaseHandler.insertProjectImage(popupVisible.fileName, popupVisible.projectId, exposure, gain, voltage, current, -1, -1, 0,"",1,1,1,userid)

            if(errorcode){
                ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۰۰)")
                return;
            }
            let newProjectImage = DatabaseHandler.getProjectImageByFilename(popupVisible.fileName)
            if(newProjectImage===-1){
                ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۱)")
                return;
            }
            let jsonObject = JSON.parse(newProjectImage)
            RealtimeImageProvider.addNewImage(jsonObject.id)
            ArmanClass.notify("Success", "عکسبرداری با موفقیت انجام شد")
            popupVisible.close()
        }
        onDeleteImage :{
            ArmanClass.notify("Info", "تصویر مريي ذخیره نشد")
            popupVisible.close()
        }
    }

    PopupLoadingAutomaticShooting{
        id: idPopupLoadingAutomaticShooting
        anchors.centerIn: parent
    }

    Rectangle{
        id: realTimeImage
        anchors.left: parent.left; anchors.leftMargin: Screen.width*0.004166 //8
        anchors.top: parent.top; anchors.topMargin: Screen.height*0.0074 //8
        width: widthRealTimeImage ; height: heightRealTimeImage
        color: MyStyle.colorBackground
        radius: Screen.width*0.00208 //4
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
        ImageViewer{
            property int mycurrentFrameNumber: 0;
            id: imageViewerCapture
            imagesource: "image://RealtimeImageProvider/image/" + imageViewerCapture.mycurrentFrameNumber
            Connections {
                target: RealtimeImageProvider
                function onSignalNewFrameReady() {
                    imageViewerCapture.mycurrentFrameNumber += 1
                    imageViewerCapture.initialize()
                }
            }
        }
        MyIcon{
            sourceIcon: "qrc:/icons/help-circle.svg"
            colorIcon: MyStyle.colorPrimary
            sizeIcon: Screen.width*0.01875//36
            anchors.left: parent.left
            MouseArea{
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Qt.openUrlExternally(help_file_path)
            }
        }
    }

    BoxDetail{
        id: boxDetail
        anchors.left: realTimeImage.right;
        anchors.top: parent.top;
        width: widthBoxDetail ; height: heightBoxDetail
        projectId : projectindex
    }

    SystemHardwareStatus{
        width: Screen.width*0.46875 //900
        height: Screen.height*0.2777 //300
        id: idSystemHardwareStatus
        visible: false
        z:1
        x:Screen.width*0.49479 //950
        y:Screen.height*0.07407 //80
        anchors.centerIn: null
    }

    Column{
        anchors.left: boxDetail.right; anchors.leftMargin: Screen.width*0.004166 //8
        anchors.top: parent.top; anchors.topMargin: Screen.height*0.0074 //8
        width: widthBoxController ; height: (Screen.height)
        spacing: Screen.height*0.0074 //8
        Rectangle{
            width: parent.width
            height: Screen.height*0.0444 //48
            color: MyStyle.colorBackground
            radius: Screen.width*0.00208 //4
            Row{
                width: parent.width; height: parent.height
                layoutDirection: Qt.RightToLeft
                spacing: Screen.width*0.004166 //8
                rightPadding: Screen.width*0.004166 //8

                MyButton{
                    id :bgBack
                    widthButton: parent.height-Screen.height*0.01481 //16
                    heightButton: parent.height-Screen.height*0.01481 //16
                    sourceIcon : "qrc:/icons/back.svg"
                    anchors.verticalCenter: parent.verticalCenter
                    onBtnClicked: function() {
                        // stop camera
                        RealtimeImageProvider.stopCamera()

                        // stop x
                        GCUHandler.stop()

                        // finally trigger the signal
                        btnBackClicked()

                        //turn RGB to green
                        CCUHandler.setRGB(false)
                    }
                }
                Text {
                    id: nameProject
                    anchors.verticalCenter: parent.verticalCenter
                    text: "نام پروژه : " + textNameProject.substring(0,8)+"   تاریخ ایجاد: " + ctimeProject
                    width: parent.width - 2*(parent.height-Screen.height*0.01481 /*16*/)-2*parent.spacing-2*parent.rightPadding
                    font.pointSize: Screen.width*0.00625 //12
                    color: MyStyle.colorText
                }
                MyButton{
                    id: idIconSystemHardwareStatus
                    widthButton: parent.height-Screen.height*0.01481 //16
                    heightButton: parent.height-Screen.height*0.01481 //16
                    bgColorButton: "transparent"
                    hoverColorBgButton : "transparent"
                    hoverColorTextButton : MyStyle.colorPrimary
                    sourceIcon : "qrc:/icons/info.svg"
                    anchors.verticalCenter: parent.verticalCenter
                    onBtnEntered : idSystemHardwareStatus.visible = true
                    onBtnExited : idSystemHardwareStatus.visible = false
                }
            }
        }

        BoxController{
            id: boxController
            anchors.left: boxDetail.right; anchors.leftMargin: Screen.width*0.004166 //8
            width: widthBoxController ; height: heightBoxController
            projectId : projectindex
            userId:userid
            averageImaging : boxDetail.averageImaging
            countAverageImaging : boxDetail.countAverageImaging
            onPopupAutomaticShooting : {
                popupAuto.open()
            }
            onPopupVisibleImage : function (filename,projectid) {
                popupVisible.fileName = filename
                popupVisible.projectId = projectid
                popupVisible.sourceImage = "file://" + rootProject + projectid + "/thumb/" + filename + thumbFormat
                popupVisible.open()
            }
        }
    }


    PhotosTaken{
        id:photosTaken
        projectId: parseInt(projectindex)
        anchors.left: realTimeImage.left
        anchors.top: realTimeImage.bottom;
        anchors.topMargin: Screen.height*0.0037 //4
        width: widthPhotosTaken ; height: heightPhotosTaken
    }

}
