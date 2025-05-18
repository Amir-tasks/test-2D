import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.11
import QtQuick.Layouts 1.3
import "qrc:/"
import "qrc:/Component/Base"

Rectangle {
    id: detectorController

    property int marginBox: Screen.width*0.00833//16
    property int heightBox: Screen.height*0.025 + Screen.height*0.01481 //16
    property int heightButton: Screen.height*0.032 + Screen.height*0.01481 //16
    property int sizeTextTittle: Screen.width*0.00625 //12
    property int voltage: GCUHandler.getVoltage()
    property int current: GCUHandler.getCurrent()
    property int projectId
    property int userId
    property string projectName: (ArmanClass.getPname() === "") ? "P103" : ArmanClass.getPname()
    property int bitDepth: ArmanClass.getBitDepth()
    property int countAverageImaging: 0
    property int countAverageImagingReminding: 0
    property bool averageImaging: false

    width: Screen.height*0.46 ; height: (Screen.height)
    color: MyStyle.colorBackground
    anchors.leftMargin : Screen.width*0.004166 //8
    anchors.topMargin: Screen.height*0.0074 //8
    radius: Screen.width*0.00208 //4
    clip: true


    Connections {
        target: RealtimeImageProvider
        onSignalAverageImagingEnd : function(fileName) {
            // get date from handlers and providers
            let exposure = RealtimeImageProvider.getExposure()
            let gain = RealtimeImageProvider.getGain();
            let voltage = 0
            let current = 0


            let filename = fileName

            // if filename was emtpy, we must had an error in capturing
            if (filename === "")
            {
                ArmanClass.notify("Error", "عملیات عکسبرداری دوربین ناموفق شد. لطفا مجدد امتحان فرمایید")
                return
            }

            // QString Filename, int ProjectId, int Exposure,  int Gamma, int Volltage, int Current, int OrderX, int OrderY , bool is_edit
            // note because of normal capturing we must set the order_x and order_y to -1
            let errorcode = DatabaseHandler.insertProjectImage(filename, projectId, exposure, gain, voltage, current, -1, -1, 0,"",1,1,1,userId)

            if(errorcode){
                ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۰۰)")
                return;
            }
            let newProjectImage = DatabaseHandler.getProjectImageByFilename(filename)
            if(newProjectImage===-1){
                ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۱)")
                return;
            }
            let jsonObject = JSON.parse(newProjectImage)
            RealtimeImageProvider.addNewImage(jsonObject.id)
            ArmanClass.notify("Success", "عکسبرداری با موفقیت انجام شد")
            popupAverageImaging.close()
            averageImagingBtnTimer.stop()
        }

        onSignalAverageImagingProcces : function(count) {
            countAverageImagingReminding = count
        }
    }


    Connections {
        target: DeviceHandler
        onSignalCaptureImageByKeys: function() {
            // check the camera mode
            if(RealtimeImageProvider.getCameraMode() === 0) {
                ArmanClass.notify("Error", "برای عکسبرداری باید آشکارساز روشن باشد ")
                return
            }

            // get date from handlers and providers
            let exposure = RealtimeImageProvider.getExposure()
            let gain = RealtimeImageProvider.getGain();


            let filename = RealtimeImageProvider.captureNormal(projectId);

            // if filename was emtpy, we must had an error in capturing
            if (filename === "")
            {
                ArmanClass.notify("Error", "عملیات عکسبرداری دوربین ناموفق شد. لطفا مجدد امتحان فرمایید")
                return
            }

            // QString Filename, int ProjectId, int Exposure,  int Gamma, int Volltage, int Current, int OrderX, int OrderY , bool is_edit
            // note because of normal capturing we must set the order_x and order_y to -1
            let errorcode = DatabaseHandler.insertProjectImage(filename, projectId, exposure, gain, voltage, current, -1, -1, 0,"",1,1,1)

            if(errorcode){
                ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۰۰)")
                return;
            }
            let newProjectImage = DatabaseHandler.getProjectImageByFilename(filename)
            if(newProjectImage===-1){
                ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۱)")
                return;
            }
            let jsonObject = JSON.parse(newProjectImage)
            RealtimeImageProvider.addNewImage(jsonObject.id)
            ArmanClass.notify("Success", "عکسبرداری با موفقیت انجام شد")
        }
    }


    Connections {
        target: DeviceHandler
        function onSignalDetectorByKeys(detectorCommand) {
            if(detectorCommand === true){
                RealtimeImageProvider.startCamera();
                btnCamera1.updatePressed(true)
            }
            else if(detectorCommand === false){
                RealtimeImageProvider.stopCamera();
                btnCamera1.updatePressed(false)
            }
        }
    }

    Connections {
        target: RealtimeImageProvider
        onSignalError: function(errMessage) {
            ArmanClass.notify("Error", errMessage)
            btnCamera1.updatePressed(false)
        }
    }

    Component.onCompleted: {
        // get latest state of detector
        let exposure = RealtimeImageProvider.getExposure() / 1000
        let gain = RealtimeImageProvider.getGain()


        RealtimeImageProvider.setNormalization(false, projectId)
        RealtimeImageProvider.setHistogramEqualization(false)
        RealtimeImageProvider.setCalibrationMode(false)
        RealtimeImageProvider.setInvert(false)
        RealtimeImageProvider.setSharpening(false)
        RealtimeImageProvider.setMedianImage(1)
        RealtimeImageProvider.setLevel(1,1,(bitDepth === 16) ? 65535 : 255)

        //VisibleImageProvider.startCamera()

        //disable ccu watchdog
        CCUHandler.setWD(false);

        if(RealtimeImageProvider.getCameraMode() === 1 ){
            btnCamera1.updatePressed(true)
        } else {
            btnCamera1.updatePressed(false)
        }

        spinBoxDetectorExposure.inputValue = exposure
        RealtimeImageProvider.setExposure(spinBoxDetectorExposure.inputValue * 1000)
        spinBoxDetectorGain.inputValue = 1
        RealtimeImageProvider.setGain(parseInt(spinBoxDetectorGain.inputValue))
    }

    LoadingPopup{
        id: popupAverageImaging
        x: -(Screen.width - boxController.width) + (Screen.width)/2 - Screen.width*0.1041 //200
        y: -(parent.height)/2 + Screen.height*0.37037 //400
        modal: true
        focus: true
        anchorsCenter: false
        haveCancelButton: true
        textAlert: `در حال تصویر برداری میانگین\nتعداد تصویر باقی مانده : ${((countAverageImagingReminding == 0)) ? countAverageImaging : countAverageImagingReminding}`
        onCancelBtnClicked:{
            popupAverageImaging.close()
            averageImagingBtnTimer.stop()
            RealtimeImageProvider.averageImagingCancle(true)
            GCUHandler.stop()
            ArmanClass.notify("Info","تصویر برداری میانگین متوقف شد.")
        }
    }


    ScrollBar {
        id: vbar
        hoverEnabled: true
        active: hovered || pressed
        orientation: Qt.Vertical
        size: detectorController.height / mainColumn.height
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.bottom: parent.bottom
    }

    Column {
        id: mainColumn
        y: -vbar.position * height
        width: parent.width - Screen.width*0.0166 //32
        spacing: Screen.height*0.0074 //8
        rightPadding: Screen.width*0.0083 //16
        leftPadding: Screen.width*0.0083 //16
        topPadding: Screen.height*0.0074 //8


        Row{
            id: boxContents1
            width: parent.width
            spacing: Screen.height*0.0074 //8
            Rectangle{
                width: parent.width/2
                height: heightBox
                color: "transparent"
                MyButtonToggle{
                    id: btnCamera1
                    widthButton : parent.width
                    heightButton : parent.height
                    textButton : "نمایش آشکارساز"
                    textEnableButton : "توقف آشکارساز"
                    anchors.right: parent.right;
                    anchors.verticalCenter: parent.verticalCenter
                    fontPointSize : Screen.width*0.00625 //12
                    onBtnClicked :{
                        if(btnCamera1.pressedButton) {
                            RealtimeImageProvider.startCamera();
                        }
                        else {
                            RealtimeImageProvider.stopCamera();
                        }
                    }
                }

                Connections {
                    target: CCUHandler
                    onSignalStitchStart: function (cols,rows) {
                    }

                    onSignalStitchDone: function() {
                        GCUHandler.stop()
                        RealtimeImageProvider.stopCamera();
                    }
                    onSignalStitchStop: function() {
                        GCUHandler.stop()
                        RealtimeImageProvider.stopCamera();
                    }
                }
            }


            Rectangle{
                id: bgTakingPictures1
                width: parent.width/2 ; height: heightBox
                color: "transparent"
                MyButton{
                    widthButton : parent.width - Screen.width*0.004166 //8
                    heightButton : parent.height
                    textButton : "عکسبرداری ایکس"
                    sourceIcon: "qrc:/icons/camera.svg"
                    anchors.right: parent.right;
                    anchors.verticalCenter: parent.verticalCenter
                    fontPointSize : Screen.width*0.005729 //11
                    onBtnClicked :{
                        // check the camera mode
                        if(RealtimeImageProvider.getCameraMode() === 0) {
                            ArmanClass.notify("Error", "برای عکسبرداری باید آشکارساز روشن باشد ")
                            return
                        }

                        if (averageImaging) {
                            if ((countAverageImaging == 0)) {
                                ArmanClass.notify("Error", "برای عکسبرداری میانگین نباید تعداد تصاویر صفر باشد ")
                                return
                            }

                            averageImagingBtnTimer.running = true

                            // get date from handlers and providers
                            let exposure = RealtimeImageProvider.getExposure()
                            RealtimeImageProvider.captureAverage(projectId ,countAverageImaging , exposure);
                        } else {
                            // get date from handlers and providers
                            let exposure = RealtimeImageProvider.getExposure()
                            let gain = RealtimeImageProvider.getGain();
                            let voltage = voltagee.text
                            let current = currentt.text


                            let filename = RealtimeImageProvider.captureNormal(projectId);

                            // if filename was emtpy, we must had an error in capturing
                            if (filename === "")
                            {
                                ArmanClass.notify("Error", "عملیات عکسبرداری دوربین ناموفق شد. لطفا مجدد امتحان فرمایید")
                                return
                            }

                            // QString Filename, int ProjectId, int Exposure,  int Gamma, int Volltage, int Current, int OrderX, int OrderY , bool is_edit
                            // note because of normal capturing we must set the order_x and order_y to -1
                            let errorcode = DatabaseHandler.insertProjectImage(filename, projectId, exposure, gain, voltage, current, -1, -1, 0,"",1,1,1,userId)

                            if(errorcode){
                                ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۰۰)")
                                return;
                            }
                            let newProjectImage = DatabaseHandler.getProjectImageByFilename(filename)
                            if(newProjectImage===-1){
                                ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۱)")
                                return;
                            }
                            let jsonObject = JSON.parse(newProjectImage)
                            RealtimeImageProvider.addNewImage(jsonObject.id)
                            ArmanClass.notify("Success", "عکسبرداری با موفقیت انجام شد")
                        }
                    }
                    Timer {
                        id : averageImagingBtnTimer
                        interval: 1000
                        running: false;
                        repeat: true
                        triggeredOnStart: true
                        onTriggered:{
                            if (countAverageImaging > 0) {
                                popupAverageImaging.open()
                            }
                            else {
                                popupAverageImaging.close()
                            }
                        }
                    }
                }
            }
        }

        Column{
            width: parent.width
            spacing: Screen.height*0.0074 //8

            Rectangle{
                width: parent.width
                height: heightBox
                color: "transparent"

                Text {
                    id: txtTitle2
                    text: "مشخصات عکسبرداری"
                    font.styleName: "Medium"
                    color : MyStyle.colorText
                    anchors.right: parent.right
                    anchors.rightMargin: Screen.width*0.004166 //8
                    anchors.verticalCenter: parent.verticalCenter
                }

                MyIcon {
                    id: iconAccordion2
                    sourceIcon: ""
                    sizeIcon: Screen.width*0.00833 //16
                    anchors.left: parent.left
                    anchors.leftMargin: Screen.width*0.004166 //8
                    anchors.verticalCenter: parent.verticalCenter
                    rotation: 0
                }

                MouseArea{
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        boxContents2.state = (boxContents2.state === "open") ? "close" : "open"
                    }
                }
            }

            Column{
                id: boxContents2
                width: parent.width
                height: 100
                spacing: Screen.height*0.0037 //4

                GridLayout {
                    layoutDirection: Qt.RightToLeft
                    width: parent.width;
                    columns: 2; columnSpacing: 0; rowSpacing: 0

                    Rectangle{
                        id: bgTitleExposureTime
                        width: parent.width/5
                        height: heightBox
                        color: "transparent"
                        Text {
                            font.styleName: "Medium"
                            font.pointSize: sizeTextTittle
                            text: ": Exposure"
                            anchors.right: parent.right; /*anchors.rightMargin: marginBox*/
                            anchors.verticalCenter: parent.verticalCenter
                            color: MyStyle.colorText
                        }
                    }
                    Rectangle{
                        id: bgControllerExposureTime
                        width: parent.width/2
                        height: heightBox
                        color: "transparent"
                        MySpinBox{
                            id: spinBoxDetectorExposure
                            anchors.left: parent.left; /*anchors.leftMargin: marginBox*/
                            editable : true
                            unit:" ms"
                            step: 50
                            inputValue: 50
                            lowerlimit: 50
                            upperlimit: 5000
                            onIncrease: function() {
                                RealtimeImageProvider.setExposure(inputValue * 1000)
                            }
                            onDecrease: function() {
                                RealtimeImageProvider.setExposure(inputValue * 1000)
                            }
                        }
                    }

                    Rectangle{
                        id: bgTitleGain
                        width: parent.width/2
                        height: heightBox
                        color: "transparent"
                        Text {
                            font.styleName: "Medium"
                            font.pointSize: sizeTextTittle
                            text: ": Gain"
                            anchors.right: parent.right; /*anchors.rightMargin: marginBox*/
                            anchors.verticalCenter: parent.verticalCenter
                            color: MyStyle.colorText
                        }
                    }
                    Rectangle{
                        id: bgControllerGain
                        width: parent.width /2
			height: heightBox
                        color: "transparent"

                        MySpinBox{
                            id: spinBoxDetectorGain
                            rtlDirection: false
                            editable : true
                            anchors.left: parent.left
                            unit:" x"
                            step: 1
                            inputValue: 1
                            lowerlimit: 1
                            upperlimit: 39
                            onIncrease: set_gain_value()
                            onDecrease: set_gain_value()

                            function set_gain_value(){
                                let detectortype=RealtimeImageProvider.getDetectorType()
                                if(detectortype===-1){
                                    ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۲۷)")
                                    return
                                }
                                let gainValue = inputValue
                                RealtimeImageProvider.setGain(gainValue)
                            }
                        }
                    }
                }

                Row {
                    width: parent.width
                    height: Screen.height*0.02592 //28

                    Rectangle {
                        width: parent.width/2
                        height: parent.height
                        color: "transparent"
                        Row {
                            width: parent.width
                            height: parent.height
                            layoutDirection: Qt.RightToLeft
                            Text {
                                font.styleName: "Medium"
                                font.pointSize: Screen.width*0.00625
                                width: parent.width/4
                                text: "ولتاژ : "
                                anchors.verticalCenter: parent.verticalCenter
                                color: MyStyle.colorText
                            }
                            MyTextField{
                                id : voltagee
                                width:parent.width/4
                                height : Screen.height*0.03
                                text : "100"
                                anchors.verticalCenter: parent.verticalCenter
                                validator: RegExpValidator { regExp: /[0-9]+/ }
                            }
                        }
                    }
                    Rectangle {
                        width: parent.width/2
                        height: parent.height
                        color: "transparent"
                        Row {
                            width: parent.width
                            height: parent.height
                            layoutDirection: Qt.RightToLeft
                            Text {
                                font.styleName: "Medium"
                                font.pointSize: Screen.width*0.00625
                                width: parent.width/4
                                text: "جریان : "
                                anchors.verticalCenter: parent.verticalCenter
                                color: MyStyle.colorText
                            }
                            MyTextField{
                                id : currentt
                                width:parent.width/4
                                height : Screen.height*0.03
                                text : "2000"
                                anchors.verticalCenter: parent.verticalCenter
                                validator: RegExpValidator { regExp: /[0-9]+/ }
                            }
                        }
                    }
                }
            }
        }
    }
}

