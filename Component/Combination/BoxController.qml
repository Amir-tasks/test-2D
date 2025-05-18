import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.11
import QtQuick.Layouts 1.3
import "qrc:/"
import "qrc:/Component/Base"

Rectangle {
    id: boxController
    
    property int marginBox: Screen.width*0.00833//16
    property int heightBox: Screen.height*0.025 + Screen.height*0.01481 //16
    property int heightButton: Screen.height*0.032 + Screen.height*0.01481 //16
    property int widthBox: Screen.height*0.46 - Screen.height*0.04444//48
    property int sizeTextTittle: Screen.width*0.00625 //12
    property int voltage: GCUHandler.getVoltage()
    property int current: round(GCUHandler.getCurrent())
    property bool doorOpen: false // true
    property bool emsPressed: false // true
    property bool calibrationMode: false //
    property bool calibrationPage: false
    property int projectId
    property int userId
    property bool gcuUpdateFromFeedback : false
    property int status_unicomp: GCUHandler.getStatusUnicomp()
    property string sourceType: (GCUHandler.getSourceType() === "") ? "AMF" : GCUHandler.getSourceType()
    property string projectName: (ArmanClass.getPname() === "") ? "P103" : ArmanClass.getPname()
    property int bitDepth: ArmanClass.getBitDepth()
    property int countAverageImaging: 0
    property bool averageImaging: false
    property int countAverageImagingReminding: 0
    signal popupAutomaticShooting
    signal popupVisibleImage(string filename , int projectid)

    width: Screen.height*0.46 ; height: (Screen.height)
    color: MyStyle.colorBackground
    anchors.leftMargin : Screen.width*0.004166 //8
    anchors.topMargin: Screen.height*0.0074 //8
    radius: Screen.width*0.00208 //4
    clip: true

    function round(number){
        var counter = 0
        while(1) {
            number = number - 50
            if (number > 50) {
                counter++
            } else {
                break
            }
        }
        return 50 * (counter+2)
    }
    function movement(step) {
        spinBoxMoveObject.step = step*10
    }

    Connections {
        target: RealtimeImageProvider
        onSignalAverageImagingEnd : function(fileName) {
            // get date from handlers and providers
            let exposure = RealtimeImageProvider.getExposure()
            let gain = RealtimeImageProvider.getGain();
            let voltage = GCUHandler.getVoltage()
            let current = round(GCUHandler.getCurrent())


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

            // check the generator state
            if(GCUHandler.getMode() === 0) {
                ArmanClass.notify("Error", "برای عکسبرداری باید منبع تابش روشن باشد ")
                return
            }

            // get date from handlers and providers
            let exposure = RealtimeImageProvider.getExposure()
            let gain = RealtimeImageProvider.getGain();
            let voltage = GCUHandler.getVoltage()
            let current = round(GCUHandler.getCurrent())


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

    Connections {
        target: DeviceHandler
        function onSignalSourceByKeys(sourceCommand) {
            GCUHandler.cState()
            if(sourceCommand === true){
                if(!GCUHandler.isAllowedTurnOn())
                {
                    ArmanClass.notify("Success", "تابش ایکس به دلیل محدودیت دسترسی به مولد امکانپذیر نمی باشد\nلطفا مجددا امتحان نمایید")
                    btnRadiationX.updatePressed(false)
                    return
                }

                if(CCUHandler.isDoorOpen())
                {
                    ArmanClass.notify("Error", "درب دستگاه باز است")
                    btnRadiationX.updatePressed(false)
                    return
                }

                if(CCUHandler.isEmergencyButtonPressed())
                {
                    ArmanClass.notify("Error", "دکمه توقف اضطراری فشرده شده است")
                    btnRadiationX.updatePressed(false)
                    return
                }
                var obj = JSON.parse(GCUHandler.getStatus());
                if ( obj.SW_Tube_Temp ) {
                    ArmanClass.notify("Error", "دمای مولد بالاتر از حد مجاز است لطفا تا خنک شدن مولد صبر نمایید")

                    btnRadiationX.updatePressed(false)
                    return
                }

                //set current value of voltage and current


                let isDone = GCUHandler.start();
                if (isDone)
                {
                    ArmanClass.notify("Success", "دستور تابش ایکس ارسال شد\nلطفا منتظر بمانید")
                    btnRadiationX.updatePressed(true)
                    //ArmanClass.notify("Warning","دستگاه در حال تابش اشعه می باشد")
                }
                else
                {
                    ArmanClass.notify("Error", "سامانه قادر به تابش ایکس نمی باشد")
                    btnRadiationX.updatePressed(false)
                }
            }
            else if(sourceCommand === false){
                let isDone = GCUHandler.stop();
                if(isDone)
                {
                    btnRadiationX.updatePressed(false);
                    //ArmanClass.notify("Success","تابش به اتمام رسید میتوانید درب را باز کنید")
                }
                else
                {
                    ArmanClass.notify("Error", "سامانه قادر به قطع تابش نمی باشد")
                    btnRadiationX.updatePressed(true);
                }
            }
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
        target: CCUHandler
        function onSignalStitchStart(cols,rows) {
        }

        function onSignalStitchDone() {
            GCUHandler.stop()
            RealtimeImageProvider.stopCamera();
        }
        function onSignalStitchStop() {
            GCUHandler.stop()
            RealtimeImageProvider.stopCamera();
        }
    }

    Connections {
        target: CCUHandler
        function onSignalInitiallizeDone() {
            ArmanClass.notify("success", "سامانه های حرکتی آماده می باشند")
        }
        function onSignalUpdateDoor(status){
            doorOpen = status
        }
        function onSignalUpdateEMS(status){
            emsPressed = status;
            if (emsPressed) {
                ArmanClass.notify("Error", "دکمه توقف اضطراری فشرده شده است")
            } else {
                ArmanClass.notify("success", "دکمه توقف اضطراری رها شده است")
            }
        }
    }

    Connections {
        target: GCUHandler

        onSignalStatus: function(msg) {
            if(gcuUpdateFromFeedback === true ){
                spinBoxVoltage.inputValue = GCUHandler.getVoltage()
                spinBoxCurrent.inputValue = round(GCUHandler.getCurrent())
            }
        }

        onSignalXRayOn: function() {
            btnRadiationX.updatePressed(true)
            CCUHandler.setRGB(true)
            //start detector
            btnCamera1.updatePressed(true)
            RealtimeImageProvider.startCamera();
            gcuUpdateFromFeedback = true

        }

        onSignalXRayOff: function() {
            btnRadiationX.updatePressed(false)
            RealtimeImageProvider.stopCamera();
            btnCamera1.updatePressed(false)
            CCUHandler.setRGB(false)
            gcuUpdateFromFeedback = false
            spinBoxVoltage.inputValue = GCUHandler.getVoltage()
            spinBoxCurrent.inputValue = round(GCUHandler.getCurrent())
        }

        onSignalDoorOpen: function() {
            //ArmanClass.notify("Info","درب دستگاه باز است")
            doorOpen = true;
        }

        onSignalDoorClose: function() {
            //ArmanClass.notify("Info","درب دستگاه بسته است")
            doorOpen = false;
        }

        onSignalRemainAllow: function(remainingTime) {
            ArmanClass.notify("Info", `زمان باقی مانده برای تابش ایکس ${remainingTime} ثانیه می باشد`)
        }

        onSignalRemainForbidden: function(remainingTime) {
            ArmanClass.notify("Info", `زمان باقی مانده برای استراحت تابش ایکس ${remainingTime} ثانیه می باشد`)
        }

        onSignalMaxTimeUsed: function() {
            ArmanClass.notify("Error", "منبع به دلیل استفاده بیش از حد متوقف شده است\nلطفا تا پایان زمان استراحت مولد صبر نمایید")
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
        GCUHandler.stop()

        if (sourceType === "AMF") {
            leakCheckBtn.disableButton = false
        } else if (sourceType === "UNICOMP") {
            leakCheckBtn.disableButton = true
            coolDownBtn.disableButton = true
            status_unicomp = GCUHandler.getStatusUnicomp()
            idBtnWarmUp.disableButton = (status_unicomp === 1 || status_unicomp === 2 || status_unicomp === 3|| status_unicomp === 4|| status_unicomp === 5 || status_unicomp === 8)? true : false
        }

        // get latest state of gcu
        if(calibrationMode){
            //initialize gcu parameters
            spinBoxVoltage.inputValue = GCUHandler.getVoltage()
            spinBoxCurrent.inputValue = round(GCUHandler.getCurrent())
        }
        else{
            let voltage = 60;//GCUHandler.getVoltage()
            let current = 100;//GCUHandler.getCurrent()
        }
        // get latest state ccu
        let isDoorOpen = CCUHandler.isDoorOpen()
        let objectX = CCUHandler.getObjectX()
        let objectY = CCUHandler.getObjectY()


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

        // update the door state
        doorOpen = isDoorOpen

        // update the state of object
        spinBoxMoveObject.inputValue1 = objectX
        spinBoxMoveObject.inputValue2 = objectY
        CCUHandler.homing()

        // update the state of generator(voltage and current)
        spinBoxVoltage.inputValue = voltage
        GCUHandler.setVoltage(spinBoxVoltage.inputValue)

        spinBoxCurrent.inputValue = current
        GCUHandler.setCurrent(spinBoxCurrent.inputValue)

        GCUHandler.setLoggingMode(11);

        if(RealtimeImageProvider.getCameraMode() === 1 ){
            btnCamera1.updatePressed(true)
        } else {
            btnCamera1.updatePressed(false)
        }

        if(GCUHandler.getMode() === 1 ){
            btnRadiationX.updatePressed(true)
            CCUHandler.setRGB(true)
        }
        else{
            btnRadiationX.updatePressed(false)
            CCUHandler.setRGB(false)
        }


        spinBoxDetectorExposure.inputValue = exposure
        RealtimeImageProvider.setExposure(spinBoxDetectorExposure.inputValue * 1000)
        spinBoxDetectorGain.inputValue = 1
        RealtimeImageProvider.setGain(parseInt(spinBoxDetectorGain.inputValue))

        var minLimitation = DatabaseHandler.getMinlimitationsCalibration(projectName)
        var minLimitationJson = JSON.parse(minLimitation);
        spinBoxMoveObject.lowerlimit1 = minLimitationJson.xMin
        spinBoxMoveObject.lowerlimit2 = minLimitationJson.yMin
        spinBoxVoltage.lowerlimit = minLimitationJson.volMin
        spinBoxCurrent.lowerlimit = minLimitationJson.curMin

        var maxLimitation = DatabaseHandler.getMaxlimitationsCalibration(projectName)
        var maxLimitationJson = JSON.parse(maxLimitation);
        spinBoxMoveObject.upperlimit1 = maxLimitationJson.xMax
        spinBoxMoveObject.upperlimit2 = maxLimitationJson.yMax
        spinBoxVoltage.upperlimit = maxLimitationJson.volMax
        spinBoxCurrent.upperlimit = maxLimitationJson.curMax

    }

    LoadingPopup{
        id: popupLeakCheck
        x: -(Screen.width - boxController.width) + (Screen.width-width)/2
        y: (parent.height-height)/2
        modal: true
        focus: true
        anchorsCenter: false
        haveCancelButton: true
        textAlert: "در حال بررسی Leak"
        onCancelBtnClicked:{
            //popupLeakCheck.close()
            GCUHandler.cancelLeakCheck()
            ArmanClass.notify("Info","دستور لغو leak check به مولد ارسال شد")
            GCUHandler.setVoltage(60)
            GCUHandler.setCurrent(100)
            spinBoxVoltage.inputValue = GCUHandler.getVoltage()
            spinBoxCurrent.inputValue = round(GCUHandler.getCurrent())
        }
    }

    LoadingPopup{
        id: popupCoolDown
        x: -(Screen.width - boxController.width) + (Screen.width-width)/2
        y: (parent.height-height)/2
        modal: true
        focus: true
        anchorsCenter: false
        haveCancelButton: true
        textAlert: "در حال بررسی Cool"
        onCancelBtnClicked:{
            popupCoolDown.close()
            gcucoolDownBtnTimer.stop()
            GCUHandler.stop()
            ArmanClass.notify("Info","دستور لغو cool down به مولد ارسال شد")
            GCUHandler.setVoltage(60)
            GCUHandler.setCurrent(100)
        }
    }

    LoadingPopup{
        id: popupAverageImaging
        x: -(Screen.width - boxController.width) + (Screen.width-width)/2
        y: (parent.height-height)/2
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

    LoadingPopup{
        id: popupWarmUp
        x: -(Screen.width - boxController.width) + (Screen.width-width)/2
        y: (parent.height-height)/2
        anchorsCenter: false
        modal: true
        focus: true
        haveCancelButton: true
        textAlert: (sourceType === "AMF") ? `مولد در حال پیش گرمایش دستگاه میباشد ، لطفا صبر کنید\n
ولتاژ : ${GCUHandler.getVoltage()} \n
جریان : ${round(GCUHandler.getCurrent())} \n` : `مولد در حال پیش گرمایش دستگاه میباشد ، لطفا صبر کنید\n
        مدت زمان باقی مانده : ${remindingTimeForWarmUp}\n`
        onCancelBtnClicked:{
            popupWarmUp.close()
            timerWampUp.stop()
            GCUHandler.stop()
            ArmanClass.notify("Info","دستور لغو warm up به مولد ارسال شد")
        }
    }

    PopupGCUStatus{
        id: gcuStatusPopup
        x: -(Screen.width - boxController.width) + (Screen.width-width)/2
        y: (calibrationMode) ? - Screen.height*0.13703 /*148*/+(Screen.height- height)/2 : -Screen.height*0.04444/*48*/+( Screen.height- height )/2
    }

    PopupGCUUniCompStatus{
        id: gcuUnicompStatusPopup
        status : status_unicomp
        voltagee : voltage
        currentt : current
        x: -(Screen.width - boxController.width) + (Screen.width-width)/2
        y: (calibrationMode) ? -148+(Screen.height- height)/2 : -48+( Screen.height- height )/2
    }

    PopupCCUStatus {
        id: ccuStatusPopup

        currentMotorX: spinBoxMoveObject.inputValue1
        minMotorX: spinBoxMoveObject.lowerlimit1
        maxMotorX: spinBoxMoveObject.upperlimit1

        currentMotorY: spinBoxMoveObject.inputValue2
        minMotorY: spinBoxMoveObject.lowerlimit2
        maxMotorY: spinBoxMoveObject.upperlimit2

        currentMotorZ: 0
        minMotorZ: 0
        maxMotorZ: 0

        currentMotorDZ: 0
        minMotorDZ: 0
        maxMotorDZ: 0

        currentMotorT: 0
        minMotorT: 0
        maxMotorT: 0

        currentMotorS: 0
        minMotorS: 0
        maxMotorS: 0

        x: -(Screen.width - boxController.width) + (Screen.width-width)/2
        y: (calibrationMode) ? -Screen.height*0.13703 /*148*/+(Screen.height- height)/2 : -Screen.height*0.04444/*48*/+( Screen.height- height )/2
    }

    ScrollBar {
        id: vbar
        hoverEnabled: true
        active: hovered || pressed
        orientation: Qt.Vertical
        size: boxController.height / mainColumn.height
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.bottom: parent.bottom
    }

    Column {
        id: mainColumn
        //anchors.top: parent.top;
        y: -vbar.position * height
        width: parent.width - Screen.width*0.0166 //32
        spacing: Screen.height*0.0074 //8
        rightPadding: Screen.width*0.0083 //16
        leftPadding: Screen.width*0.0083 //16
        topPadding: Screen.height*0.0074 //8

        Column{
            width: parent.width
            spacing: Screen.height*0.0074 //8

            Column{
                id: boxContents1
                width: parent.width
                spacing: Screen.height*0.0074 //8
                visible: true
                state: "open"

                Rectangle{
                    width: parent.width
                    height: heightButton
                    color: "transparent"
                    Row{
                        anchors.fill: parent
                        layoutDirection: Qt.RightToLeft
                        spacing: Screen.width*0.00416 //8
                        MyButtonToggle{
                            id: btnRadiationX
                            widthButton : parent.width/1.75
                            heightButton : parent.height
                            textButton : "تابش ایکس"
                            sourceIcon: "qrc:/icons/zap.svg"
                            bgColorButton: (disableButton === false) ? MyStyle.colorSuccess : "gray"
                            hoverColorBgButton: MyStyle.colorSuccessLight
                            textEnableButton : "توقف تابش ایکس"
                            sourceIconEnable : "qrc:/icons/zap-off.svg"
                            fontPointSize : Screen.width*0.00625 //12
                            disableButton: (doorOpen) ? true : false
                            onBtnClicked :{
                                GCUHandler.cState()
                                //btnRadiationX.loading = true
                                if(btnRadiationX.pressedButton) {
                                    if(!GCUHandler.isAllowedTurnOn())
                                    {
                                        ArmanClass.notify("Success", "تابش ایکس به دلیل محدودیت دسترسی به مولد امکانپذیر نمی باشد\nلطفا مجددا امتحان نمایید")
                                        btnRadiationX.updatePressed(false)
                                        return
                                    }

                                    if(CCUHandler.isDoorOpen())
                                    {
                                        ArmanClass.notify("Error", "درب دستگاه باز است")
                                        btnRadiationX.updatePressed(false)
                                        return
                                    }

                                    if (projectName !== "NM") {
                                        if(CCUHandler.isEmergencyButtonPressed())
                                        {
                                            ArmanClass.notify("Error", "دکمه توقف اضطراری فشرده شده است")
                                            btnRadiationX.updatePressed(false)
                                            return
                                        }
                                    }
                                    var obj = JSON.parse(GCUHandler.getStatus());
                                    if ( obj.SW_Tube_Temp ) {
                                        ArmanClass.notify("Error", "دمای مولد بالاتر از حد مجاز است لطفا تا خنک شدن مولد صبر نمایید")

                                        btnRadiationX.updatePressed(false)
                                        return
                                    }

                                    //set current value of voltage and current

                                    let isDone = GCUHandler.start();
                                    if (isDone)
                                    {
                                        ArmanClass.notify("Success", "دستور تابش ایکس ارسال شد\nلطفا منتظر بمانید")
                                        btnRadiationX.updatePressed(true)
                                        //ArmanClass.notify("Warning","دستگاه در حال تابش اشعه می باشد")
                                    }
                                    else
                                    {
                                        ArmanClass.notify("Error", "سامانه قادر به تابش ایکس نمی باشد")
                                        btnRadiationX.updatePressed(false)
                                    }
                                }
                                else {
                                    let isDone = GCUHandler.stop();
                                    if(isDone)
                                    {
                                        btnRadiationX.updatePressed(false);
                                        //ArmanClass.notify("Success","تابش به اتمام رسید میتوانید درب را باز کنید")
                                    }
                                    else
                                    {
                                        ArmanClass.notify("Error", "سامانه قادر به قطع تابش نمی باشد")
                                        btnRadiationX.updatePressed(true);
                                    }
                                }
                            }
                        }
                        Rectangle{//Divider
                            width: Screen.width*0.00052 + 1
                            height: parent.height
                            color: MyStyle.colorPrimaryLight
                            opacity: 0.2
                        }
                        Row{
                            height: parent.height
                            layoutDirection: Qt.RightToLeft
                            spacing: Screen.width*0.003125 //6
                            MyIcon {
                                sourceIcon: (doorOpen) ? "qrc:/icons/alert-circle.svg" : "qrc:/icons/check-circle.svg"
                                anchors.verticalCenter: parent.verticalCenter
                                colorIcon: (doorOpen) ? MyStyle.colorErorrLight : MyStyle.colorSuccess
                            }
                            Text {
                                text: (doorOpen) ? "در باز می‌باشد" : "در بسته می‌باشد"
                                anchors.verticalCenter: parent.verticalCenter
                                color: (doorOpen) ? MyStyle.colorErorrLight : MyStyle.colorSuccess
                                font.styleName: "Medium"
                                font.pointSize: Screen.width*0.00625 //12
                            }


                        }
                    }
                }

                Rectangle{
                    width: parent.width
                    height: heightBox/1.5
                    color: "transparent"
                    Row{
                        anchors.fill: parent
                        layoutDirection: Qt.RightToLeft
                        spacing: Screen.width*0.00625 //12
                        MyIcon {
                            sourceIcon: "qrc:/icons/alert-triangle.svg"
                            anchors.verticalCenter: parent.verticalCenter
                            colorIcon: MyStyle.colorWarning
                        }
                        Text {
                            text: "احتیاط ، هنگام فعال شدن پرتو ایکس تولید می شود."
                            anchors.verticalCenter: parent.verticalCenter
                            color: MyStyle.colorWarning
                            font.styleName: "Medium"
                            font.pointSize: Screen.width*0.0052 //10
                        }
                    }
                }

                Rectangle{
                    width: parent.width
                    height: heightBox
                    color: "transparent"
                    Row{
                        anchors.fill: parent
                        Rectangle{
                            width: parent.width/2
                            height: parent.height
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
                            width: parent.width/2
                            height: parent.height
                            color: "transparent"
                            MyButton{
                                id: idBtnWarmUp
                                widthButton : parent.width - Screen.width*0.0041 //8
                                heightButton : parent.height
                                textButton : "پیش گرمایش"
                                anchors.right: parent.right;
                                anchors.verticalCenter: parent.verticalCenter
                                fontPointSize : Screen.width*0.00625 //12
                                onBtnClicked: {
                                    GCUHandler.cState()
                                    GCUHandler.warmUp()
                                    timerWampUp.running = true
                                    ArmanClass.notify("Info","دستور warm up به مولد ارسال شد")
                                    popupWarmUp.open()
                                }
                                Timer{
                                    id: timerWampUp
                                    interval: 1000
                                    running: true;
                                    repeat: true
                                    onTriggered:{
                                        var obj = JSON.parse(GCUHandler.getStatus());
                                        if ( obj.SW_Warmup ) {
                                            popupWarmUp.open()
                                        }
                                        else
                                        {
                                            popupWarmUp.close()
                                        }
                                    }
                                }
                            }
                        }
                        Rectangle{
                            visible: false
                            width: parent.width/3
                            height: parent.height
                            color: "transparent"
                            MyButtonToggle{
                                id: btnDoor
                                widthButton : parent.width
                                heightButton : parent.height
                                textButton : "دربسته است"
                                textEnableButton : "درباز است"
                                anchors.right: parent.right;
                                anchors.verticalCenter: parent.verticalCenter
                                fontPointSize : Screen.width*0.00625 //12
                                onBtnClicked :{
                                    if(btnDoor.pressedButton) {
                                        CCUHandler.doorOpen()
                                        btnRadiationX.updatePressed(false)
                                    }
                                    else {
                                        CCUHandler.doorClose()
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle{
                    id: bgTakingPicturesStopCamera1
                    width: parent.width ; height: heightBox
                    color: "transparent"
                    Row{
                        anchors.fill: parent
                        Rectangle{
                            id: bgStopCamera1
                            width: parent.width/3; height: parent.height
                            color: "transparent"
                            MyButton{
                                id: btnTakingPictures1
                                disableButton : (projectName === "NM") ? true : false
                                widthButton : parent.width
                                heightButton : parent.height
                                textButton : "عکسبرداری خودکار"
                                sourceIcon: "qrc:/icons/auto_camera.svg"
                                anchors.right: parent.right;
                                anchors.verticalCenter: parent.verticalCenter
                                fontPointSize : Screen.width*0.005729 //11
                                onBtnClicked :{
                                    // check whether if the motors are initiallized or not
                                    if(!ArmanClass.getDebugMode()){
                                        CCUHandler.homing()
//                                        if(!CCUHandler.isHomingDone())
//                                        {
//                                            ArmanClass.notify("Warning", "سامانه در حال حرکت به موقعیت اولیه است\nلطفا صبر کنید")
//                                            spinBoxTilt.increaseFailed()
//                                            return
//                                        }

                                        if(RealtimeImageProvider.getCameraMode() === 0) {
                                            ArmanClass.notify("Error", "برای عکسبرداری باید آشکارساز روشن باشد ")
                                            return
                                        }

                                        // check the generator state
                                        if(GCUHandler.getMode() === 0) {
                                            ArmanClass.notify("Error", "برای عکسبرداری باید منبع تابش روشن باشد ")
                                            return
                                        }
                                    }
                                    // open the popup to get the value of the size of the stitch capturing
                                    popupAutomaticShooting()
                                }
                            }
                        }

                        Rectangle{
                            id: bgTakingVisiblePictures1
                            width: parent.width/3; height: parent.height
                            color: "transparent"
                            MyButton{
                                widthButton : parent.width - Screen.width*0.004166 //8
                                heightButton : parent.height
                                disableButton : (projectName === "NM") ? true : false
                                textButton : "عکسبرداری مريی"
                                sourceIcon: "qrc:/icons/camera.svg"
                                anchors.right: parent.right;
                                anchors.verticalCenter: parent.verticalCenter
                                fontPointSize : Screen.width*0.005729 //11
                                onBtnClicked :{
                                    let filename = VisibleImageProvider.captureVisiable(projectId , false)
                                    // if filename was emtpy, we must had an error in capturing
                                    if (filename === "")
                                    {
                                        ArmanClass.notify("Error", "عملیات عکسبرداری دوربین ناموفق شد. لطفا مجدد امتحان فرمایید")
                                        return
                                    }

                                    popupVisibleImage(filename,projectId)

                                }
                            }
                        }

                        Rectangle{
                            id: bgTakingPictures1
                            width: parent.width/3; height: parent.height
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

//                                     check the generator state
                                    if(GCUHandler.getMode() === 0) {
                                        ArmanClass.notify("Error", "برای عکسبرداری باید منبع تابش روشن باشد ")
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
                                        let voltage = GCUHandler.getVoltage()
                                        let current = round(GCUHandler.getCurrent())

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
                }

            Rectangle{//Divider
                width: parent.width
                height: Screen.height*0.000925 //1
                color: MyStyle.colorPrimaryLight
                opacity: 0.2
                anchors.horizontalCenter: parent.horizontalCenter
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
                    sourceIcon: "qrc:/icons/down.svg"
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
                spacing: Screen.height*0.0074 //8
                visible: false
                opacity: 0
                state: "open"

                GridLayout {
                    layoutDirection: Qt.RightToLeft
                    width: parent.width;

                    columns: 2; columnSpacing: 0; rowSpacing: 0


                    Rectangle{
                        id: bgTitleExposureTime
                        width: parent.width/5 ; height: heightBox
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
                        width: parent.width/2 ; height: heightBox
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
                        width: parent.width/2 ; height: heightBox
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
                        width: parent.width /2 ; height: heightBox
                        color: "transparent"

                        MySpinBox{
                            id: spinBoxDetectorGain
                            rtlDirection: false
                            editable : true
                            anchors.left: parent.left; /*anchors.leftMargin: marginBox*/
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

                states: [
                    State {
                        name: "open"
                        PropertyChanges { target: iconAccordion2; rotation: 180 }
                        PropertyChanges { target: boxContents2; opacity: 1  }
                        PropertyChanges { target: boxContents2; visible: true  }
                    },
                    State {
                        name: "close"
                        PropertyChanges { target: iconAccordion2; rotation: 0 }
                        PropertyChanges { target: boxContents2; opacity: 0  }
                        PropertyChanges { target: boxContents2; visible: false  }
                    }
                ]
                transitions: [
                    Transition {
                        from: "open"
                        to: "close"

                        SequentialAnimation{
                            NumberAnimation {
                                target: iconAccordion2
                                property: "rotation"
                                duration: 350
                                easing.type: Easing.InOutQuart
                            }
                            NumberAnimation {
                                target: boxContents2
                                property: "opacity"
                                duration: 350
                                easing.type: Easing.InOutQuart
                            }
                            NumberAnimation {
                                target: boxContents2
                                property: "visible"
                                duration: 0
                            }
                        }
                    },
                    Transition {
                        from: "close"
                        to: "open"
                        SequentialAnimation{
                            NumberAnimation {
                                target: iconAccordion2
                                property: "rotation"
                                duration: 350
                                easing.type: Easing.InOutQuart
                            }
                            NumberAnimation {
                                target: boxContents2
                                property: "visible"
                                duration: 0
                            }
                            NumberAnimation {
                                target: boxContents2
                                property: "opacity"
                                duration: 350
                                easing.type: Easing.InOutQuart
                            }
                        }
                    }
                ]
            }
            Rectangle{//Divider
                width: parent.width
                height:Screen.height*0.0009259 //1
                color: MyStyle.colorPrimaryLight
                opacity: 0.2
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }

        Column{
            width: parent.width
            spacing: Screen.height*0.0074 //8

            Row{
                width: parent.width
                height: heightBox

                Text {
                    id: txtTitle3
                    text: "اختلاف پتانسیل و جریان"
                    color : MyStyle.colorText
                    anchors.right: parent.right
                    anchors.rightMargin: Screen.width*0.004166 //8
                    anchors.verticalCenter: parent.verticalCenter
                }

                MyIcon {
                    id: iconAccordion3
                    sourceIcon: "qrc:/icons/down.svg"
                    sizeIcon: Screen.width*0.008333 //16
                    anchors.left: parent.left
                    anchors.leftMargin: Screen.width*0.00416 //8
                    anchors.verticalCenter: parent.verticalCenter
                    rotation: 0
                }

                MouseArea{
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        boxContents3.state = (boxContents3.state === "open") ? "close" : "open"
                    }
                }
            }

            Column{
                id: boxContents3
                width: parent.width
                spacing: Screen.height*0.01481 //16
                visible: false
                opacity: 0
                state: "open"

                GridLayout{
                    layoutDirection: Qt.RightToLeft
                    width: parent.width; //height: heightBox
                    columns: 2; columnSpacing: 0; rowSpacing: 8

                    Rectangle{
                        width: parent.width/2 ; height: heightBox
                        color: "transparent"
                        MySpinBox{
                            id: spinBoxVoltage
                            editable: true
                            rtlDirection : false
                            step: 5
                            inputValue: GCUHandler.getVoltage()
                            upperlimit: 120
                            lowerlimit: 50
                            anchors.right: parent.right
                            unit:" kV"
                            onIncrease: {
                                let isDone = GCUHandler.setVoltage(inputValue)
                                if(isDone === false)
                                {
                                    ArmanClass.notify("Error", "سامانه قادر به تغییر اختلاف پتانسیل نمی باشد")
                                    spinBoxVoltage.increaseFailed()
                                    return
                                }
                                inputValue = GCUHandler.getVoltage()
                            }
                            onDecrease: {
                                let isDone = GCUHandler.setVoltage(inputValue)
                                if(isDone === false)
                                {
                                    ArmanClass.notify("Error", "سامانه قادر به تغییر اختلاف پتانسیل نمی باشد")
                                    spinBoxVoltage.decreaseFailed()
                                    return
                                }
                                inputValue = GCUHandler.getVoltage()
                            }
                        }
                    }

                    Rectangle{
                        width: parent.width/2 ; height: heightBox
                        color: "transparent"
                        MySpinBox{
                            id: spinBoxCurrent
                            editable: true
                            rtlDirection : false
                            anchors.left: parent.left
                            step: 50
                            inputValue: round(GCUHandler.getCurrent())
                            upperlimit: 2000
                            lowerlimit: 100
                            unit:" μA"
                            onIncrease: {
                                let isDone = GCUHandler.setCurrent(inputValue)
                                if(isDone === false)
                                {
                                    ArmanClass.notify("Error", "سامانه قادر به تغییر جریان نمی باشد")
                                    spinBoxCurrent.increaseFailed()
                                    return
                                }
                                inputValue = round(GCUHandler.getCurrent())
                            }
                            onDecrease: {
                                let isDone = GCUHandler.setCurrent(inputValue)
                                if(isDone === false)
                                {
                                    ArmanClass.notify("Error", "سامانه قادر به تغییر جریان نمی باشد")
                                    spinBoxCurrent.decreaseFailed()
                                    return
                                }
                                inputValue = round(GCUHandler.getCurrent())
                            }

                        }
                    }
                }
                Row{
                    width: parent.width
                    height: Screen.height*0.03703 //40
                    spacing: Screen.width*0.004166 //8
                    MyButton{
                        widthButton:(parent.width-parent.spacing)/3; heightButton: Screen.height*0.03703 //40
                        textButton : "وضعیت مولد"
                        sourceIcon: "qrc:/icons/info.svg"
                        fontPointSize : Screen.width*0.00625 //12
                        onBtnClicked :{
                            GCUHandler.cState()
                            if (sourceType === "AMF") {
                                gcuStatusPopup.open()
                            } else if (sourceType === "UNICOMP") {
                                gcuUnicompStatusPopup.voltagee = GCUHandler.getVoltage()
                                gcuUnicompStatusPopup.currentt = GCUHandler.getCurrent()
                                gcuUnicompStatusPopup.open()
                            }
                        }
                    }

                    MyButton{
                        id : coolDownBtn
                        widthButton:(parent.width-parent.spacing)/3; heightButton: Screen.height*0.03703 //40
                        textButton : "Cool Down"
                        fontPointSize : Screen.width*0.00625 //12
                        onBtnClicked :{
                            GCUHandler.cState()
                            popupCoolDown.open()
                            ArmanClass.notify("Info","دستور cool down به مولد ارسال شد")
                            GCUHandler.coolDown()
                            gcucoolDownBtnTimer.running = true
                        }
                        Timer{
                            id : gcucoolDownBtnTimer
                            interval: 1000
                            running: false;
                            repeat: true
                            triggeredOnStart: true
                            onTriggered:{
                                var obj = JSON.parse(GCUHandler.getStatus());
                                if (obj.SW_HV_ON) {
                                    popupCoolDown.open()
                                    spinBoxVoltage.inputValue = GCUHandler.getVoltage()
                                    spinBoxCurrent.inputValue = round(GCUHandler.getCurrent())
                                }
                                else {popupCoolDown.close()}
                            }
                        }
                    }
                    MyButton{
                        id : leakCheckBtn
                        widthButton:(parent.width-parent.spacing)/3; heightButton: Screen.height*0.03703 //40
                        textButton : "Leak Check"
                        fontPointSize : Screen.width*0.007291 //14
                        onBtnClicked :{
                            GCUHandler.cState()
                            popupLeakCheck.open()
                            ArmanClass.notify("Info","دستور leak check به مولد ارسال شد")
                            GCUHandler.leakCheck()
                            gcuLeakCheckTimer.running = true
                        }
                        Timer{
                            id : gcuLeakCheckTimer
                            interval: 1000
                            running: false;
                            repeat: true
                            triggeredOnStart: true
                            onTriggered:{
                                var obj = JSON.parse(GCUHandler.getStatus());
                                if (obj.SW_LeakCheck) {
                                    popupLeakCheck.open()
                                    spinBoxVoltage.inputValue = GCUHandler.getVoltage()
                                    spinBoxCurrent.inputValue = round(GCUHandler.getCurrent())
                                }
                                else {popupLeakCheck.close()}
                            }
                        }
                    }
                }
                states: [
                    State {
                        name: "open"
                        PropertyChanges { target: iconAccordion3; rotation: 180 }
                        PropertyChanges { target: boxContents3; opacity: 1  }
                        PropertyChanges { target: boxContents3; visible: true  }
                    },
                    State {
                        name: "close"
                        PropertyChanges { target: iconAccordion3; rotation: 0 }
                        PropertyChanges { target: boxContents3; opacity: 0  }
                        PropertyChanges { target: boxContents3; visible: false  }
                    }
                ]
                transitions: [
                    Transition {
                        from: "open"
                        to: "close"

                        SequentialAnimation{
                            NumberAnimation {
                                target: iconAccordion3
                                property: "rotation"
                                duration: 350
                                easing.type: Easing.InOutQuart
                            }
                            NumberAnimation {
                                target: boxContents3
                                property: "opacity"
                                duration: 350
                                easing.type: Easing.InOutQuart
                            }
                            NumberAnimation {
                                target: boxContents3
                                property: "visible"
                                duration: 0
                            }
                        }
                    },
                    Transition {
                        from: "close"
                        to: "open"
                        SequentialAnimation{
                            NumberAnimation {
                                target: iconAccordion3
                                property: "rotation"
                                duration: 350
                                easing.type: Easing.InOutQuart
                            }
                            NumberAnimation {
                                target: boxContents3
                                property: "visible"
                                duration: 0
                            }
                            NumberAnimation {
                                target: boxContents3
                                property: "opacity"
                                duration: 350
                                easing.type: Easing.InOutQuart
                            }
                        }
                    }
                ]
            }
            Rectangle{//Divider
                width: parent.width
                height: Screen.height*0.000925+1 //1
                color: MyStyle.colorPrimaryLight
                opacity: 0.2
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }

        Column{
            width: parent.width
            spacing: Screen.height*0.0074 //8
            visible : (projectName === "NM") ? false : true

            Row{
                width: parent.width
                height: heightBox

                Text {
                    id: txtTitle4
                    text: "جابجایی"
                    color : MyStyle.colorText
                    anchors.rightMargin: Screen.width*0.004166 //8
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                }

                MyIcon {
                    id: iconAccordion4
                    sourceIcon: "qrc:/icons/down.svg"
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
                        boxContents4.state = (boxContents4.state === "open") ? "close" : "open"
                    }
                }
            }

            Column{
                id: boxContents4
                width: parent.width
                spacing: Screen.height*0.014814 //16
                visible: false
                opacity: 0
                state: "open"

                Row{
                    layoutDirection: Qt.RightToLeft
                    width: parent.width
                    height: Screen.height*0.03333 //36
                    spacing: Screen.width*0.00833 //16
                    Text {
                        id : unitTitle
                        text: "واحد اندازه :"
                        font.styleName: "Medium"
                        font.pointSize: Screen.width*0.005208 //10
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    SegmentControl2{
                        width: parent.width - unitTitle.width - Screen.width*0.00833 //16
                        widthSegmentControl: parent.width - unitTitle.width - Screen.width*0.00833 //16
                        onBtnClickedmm: function() {
                            movement(1)
                        }
                        onBtnClickedcm: function() {
                            movement(10)
                        }
                        onBtnClicked10cm: function() {
                            movement(100)
                        }
                    }
                }

                Row{
                    layoutDirection: Qt.RightToLeft
                    width: parent.width
                    height: Screen.height*0.03333 //36
                    spacing: Screen.width*0.00833 //16
                    Text {
                        text: "واحد دلخواه :"
                        font.styleName: "Medium"
                        font.pointSize: Screen.width*0.005208 //10
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    MyTextField{
                        id:unitCustomer
                        width: Screen.height*0.0666 //72
                        height: Screen.height*0.0333 //36
                        anchors.verticalCenter: parent.verticalCenter
                        validator: RegExpValidator { regExp: /[0-9]+/ }
                        onTextEdited:{
                        }
                    }
                    MyButton {
                        widthButton: Screen.height*0.0666 //72
                        heightButton: Screen.height*0.0333 //36
                        textButton : "ثبت"
                        onBtnClicked: function() {
                            if (unitCustomer.text >= 10) {
                                movement(unitCustomer.text/10)
                            } else {
                                ArmanClass.notify("Error" , "واحد دلخواه باید بزرگتراز ۱۰ باشد")
                            }
                        }
                    }
                }


                Rectangle{
                    width: parent.width ; height: (Screen.width)*0.019*3+8
                    color: "transparent"
                    MySpinBoxFourDirections {
                        id: spinBoxMoveObject
                        width: parent.width
                        height: parent.height
                        rtlDirection: false
                        anchors.right: parent.right//; anchors.leftMargin: marginBox
                        enableFixed : true
                        inputValue1:0
                        inputValue2:0
                        upperlimit1:2000
                        lowerlimit1:0
                        upperlimit2:2000
                        lowerlimit2:0
                        step:1*10
                        fixedInputValue1: "X"
                        fixedInputValue2: "Y"
                        onIncrease: function(fixedInput, value) {
                            // check whether if the motors are initiallized or not
                            if(!CCUHandler.isHomingDone())
                            {
                                ArmanClass.notify("Warning", "سامانه در حال حرکت به موقعیت اولیه است\nلطفا صبر کنید")

                                if (fixedInput === "X")
                                    spinBoxMoveObject.increase1Failed()
                                else if(fixedInput === "Y")
                                    spinBoxMoveObject.increase2Failed()

                                return
                            }

                            // try to move tilt and check whether the movement was done or not
                            let isDone = false;

                            if (fixedInput === "X")
                                isDone = CCUHandler.moveObjectX(value)
                            else if (fixedInput === "Y")
                                isDone = CCUHandler.moveObjectY(value)

                            // check whether the movement of object is done or not
                            if(!isDone)
                            {
                                ArmanClass.notify("Error", "سامانه قادر به حرکت شی نمی باشد")

                                // rollback the input value
                                if (fixedInput === "X")
                                    spinBoxMoveObject.increase1Failed()
                                else if(fixedInput === "Y")
                                    spinBoxMoveObject.increase2Failed()
                            }
                        }
                        onDecrease: function(fixedInput, value) {
//                             check whether if the motors are initiallized or not
                            if(!CCUHandler.isHomingDone())
                            {
                                ArmanClass.notify("Warning", "سامانه در حال حرکت به موقعیت اولیه است\nلطفا صبر کنید")
                                // rollback the input value
                                if (fixedInput === "X")
                                    spinBoxMoveObject.decrease1Failed()
                                else if(fixedInput === "Y")
                                    spinBoxMoveObject.decrease2Failed()
                                return
                            }

                            // try to move tilt and check whether the movement was done or not
                            let isDone = false;

                            if (fixedInput === "X")
                                isDone = CCUHandler.moveObjectX(value)
                            else if (fixedInput === "Y")
                                isDone = CCUHandler.moveObjectY(value)

                            // check whether the movement of object is done or not
                            if(!isDone)
                            {
                                ArmanClass.notify("Error", "سامانه قادر به حرکت شی نمی باشد")

                                // rollback the input value
                                if (fixedInput === "X")
                                    spinBoxMoveObject.decrease1Failed()
                                else if(fixedInput === "Y")
                                    spinBoxMoveObject.decrease2Failed()
                            }
                        }

                        Connections {
                            target: CCUHandler
                            onSignalUpdateObjectMoveX: function(x) {
                                spinBoxMoveObject.inputValue1 = x
                            }

                            onSignalUpdateObjectMoveY: function(y) {
                                spinBoxMoveObject.inputValue2 = y
                            }
                        }
                        Connections {
                            target: DeviceHandler
                            onSignalMoveByArrowKeys: function(axis,dir,command) {
                                if(command === "start"){
                                    if(axis === "X"){CCUHandler.startXMovement(dir)}
                                    else if(axis ==="Y"){CCUHandler.startYMovement(dir)}
                                }
                                else if(command === "stop"){
                                    if(axis === "X"){CCUHandler.stopXMovement()}
                                    else if(axis ==="Y"){CCUHandler.stopYMovement()}
                                }
                            }
                        }
                    }
                }
                Row{
                    width: parent.width; height: Screen.height*0.037037 //40
                    spacing: Screen.width*0.00416 //8
                    MyButton{
                        widthButton:(parent.width-parent.spacing)/2; heightButton: Screen.height*0.037037 //40
                        disableButton: false
                        textButton : "وضعیت موتورها"
                        sourceIcon: "qrc:/icons/info.svg"
                        fontPointSize : Screen.width*0.00625 //12
                        onBtnClicked :{
                            ccuStatusPopup.open()
                        }
                    }
                    MyButton{
                        id: btnHoming
                        widthButton : (parent.width-parent.spacing)/2
                        heightButton : Screen.height*0.037037 //40
                        fontPointSize : Screen.width*0.00625 //12
                        textButton : "هومینگ"
                        onBtnClicked: {
                            // if detector are moving, we shouldn't move tilt
                            CCUHandler.homing()
                            //btnHoming.loading = true
                        }

                        Connections {
                            target: CCUHandler

                            function onSignalHomingDone() {
                                //btnHoming.loading = false
                            }
                        }
                    }
                }


                states: [
                    State {
                        name: "open"
                        PropertyChanges { target: iconAccordion4; rotation: 180 }
                        PropertyChanges { target: boxContents4; opacity: 1  }
                        PropertyChanges { target: boxContents4; visible: true  }
                    },
                    State {
                        name: "close"
                        PropertyChanges { target: iconAccordion4; rotation: 0 }
                        PropertyChanges { target: boxContents4; opacity: 0  }
                        PropertyChanges { target: boxContents4; visible: false  }
                    }
                ]
                transitions: [
                    Transition {
                        from: "open"
                        to: "close"

                        SequentialAnimation{
                            NumberAnimation {
                                target: iconAccordion4
                                property: "rotation"
                                duration: 350
                                easing.type: Easing.InOutQuart
                            }
                            NumberAnimation {
                                target: boxContents4
                                property: "opacity"
                                duration: 350
                                easing.type: Easing.InOutQuart
                            }
                            NumberAnimation {
                                target: boxContents4
                                property: "visible"
                                duration: 0
                            }
                        }
                    },
                    Transition {
                        from: "close"
                        to: "open"
                        SequentialAnimation{
                            NumberAnimation {
                                target: iconAccordion4
                                property: "rotation"
                                duration: 350
                                easing.type: Easing.InOutQuart
                            }
                            NumberAnimation {
                                target: boxContents4
                                property: "visible"
                                duration: 0
                            }
                            NumberAnimation {
                                target: boxContents4
                                property: "opacity"
                                duration: 350
                                easing.type: Easing.InOutQuart
                            }
                        }
                    }
                ]
            }

            Rectangle{//Divider
                width: parent.width
                height: Screen.height*0.000925 + 1 //1
                color: MyStyle.colorPrimaryLight
                opacity: 0.2
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Rectangle{
                visible: !calibrationMode
                width: parent.width
                height: Screen.height*0.18511 //200
                color: "black"
                Image {
                    property int currentFrameNumber;
                    id: visibleImage
                    width: parent.width; height: parent.height
                    source: "image://VisibleImageProvider/image/" + visibleImage.currentFrameNumber
                    anchors.centerIn: parent


                    Connections {
                        target: VisibleImageProvider
                        onSignalNewFrameReady: {
                            visibleImage.currentFrameNumber += 1
                            //console.log("VisibleImageProvider onsignal new frame")
                        }
                    }

                    fillMode: Image.Stretch
                }
            }
        }
    }
}

