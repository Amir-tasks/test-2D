import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.11
import QtQuick.Layouts 1.3
import "qrc:/"
import "qrc:/Component/Base"

Rectangle {
    id: locationController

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

    property int marginBox: Screen.width*0.00833//16
    property int heightBox: Screen.height*0.025 + Screen.height*0.01481 //16
    property int heightButton: Screen.height*0.032 + Screen.height*0.01481 //16
    property int sizeTextTittle: Screen.width*0.00625 //12
    property int voltage: GCUHandler.getVoltage()
    property int current: round(GCUHandler.getCurrent())
    property bool doorOpen: false // true
    property bool emsPressed: false // true
    property bool calibrationMode: false //
    property int projectId
    property bool gcuUpdateFromFeedback : false

    property var aXCoefsCalibration : new Array
    property var bXCoefsCalibration : new Array
    property var aYCoefsCalibration : new Array
    property var bYCoefsCalibration : new Array
    property int aX : 0
    property int bX : 0
    property int aY : 0
    property int bY : 0
    property int bitDepth: ArmanClass.getBitDepth()
    property int coef : (bitDepth === 16) ? 65535 : 255

    width: Screen.height*0.46 ; height: (Screen.height)
    color: MyStyle.colorBackground
    anchors.leftMargin : Screen.width*0.004166 //8
    anchors.topMargin: Screen.height*0.0074 //8
    radius: Screen.width*0.00208 //4

    function locationCalibration(X0,X1,X2,X3,Y0,Y1,Y2,Y3,Xp0,Xp1,Xp2,Xp3,Yp0,Yp1,Yp2,Yp3) {
        aXCoefsCalibration[0] = (Xp0-Xp1)/(X0-X1)
        aXCoefsCalibration[1] = (Xp0-Xp2)/(X0-X2)
        aXCoefsCalibration[2] = (Xp0-Xp3)/(X0-X3)
        aXCoefsCalibration[3] = (Xp1-Xp2)/(X1-X2)
        aXCoefsCalibration[4] = (Xp1-Xp3)/(X1-X3)
        aXCoefsCalibration[5] = (Xp2-Xp3)/(X2-X3)

        bXCoefsCalibration[0] = Xp1 - (aXCoefsCalibration[0]*X1)
        bXCoefsCalibration[1] = Xp2 - (aXCoefsCalibration[1]*X2)
        bXCoefsCalibration[2] = Xp3 - (aXCoefsCalibration[2]*X3)
        bXCoefsCalibration[3] = Xp2 - (aXCoefsCalibration[3]*X2)
        bXCoefsCalibration[4] = Xp3 - (aXCoefsCalibration[4]*X3)
        bXCoefsCalibration[5] = Xp3 - (aXCoefsCalibration[5]*X3)

        aYCoefsCalibration[0] = (Yp0-Yp1)/(Y0-Y1)
        aYCoefsCalibration[1] = (Yp0-Yp2)/(Y0-Y2)
        aYCoefsCalibration[2] = (Yp0-Yp3)/(Y0-Y3)
        aYCoefsCalibration[3] = (Yp1-Yp2)/(Y1-Y2)
        aYCoefsCalibration[4] = (Yp1-Yp3)/(Y1-Y3)
        aYCoefsCalibration[5] = (Yp2-Yp3)/(Y2-Y3)

        bYCoefsCalibration[0] = Yp1 - (aYCoefsCalibration[0]*Y1)
        bYCoefsCalibration[1] = Yp2 - (aYCoefsCalibration[1]*Y2)
        bYCoefsCalibration[2] = Yp3 - (aYCoefsCalibration[2]*Y3)
        bYCoefsCalibration[3] = Yp2 - (aYCoefsCalibration[3]*Y2)
        bYCoefsCalibration[4] = Yp3 - (aYCoefsCalibration[4]*Y3)
        bYCoefsCalibration[5] = Yp3 - (aYCoefsCalibration[5]*Y3)


        var aSumX = 0
        var bSumX = 0
        var aSumY = 0
        var bSumY = 0

        for (var i = 0 ; i < aXCoefsCalibration.length ; i++) {
            aSumX += aXCoefsCalibration[i]
            bSumX += bXCoefsCalibration[i]
            aSumY += aYCoefsCalibration[i]
            bSumY += bYCoefsCalibration[i]
        }

        aX = aSumX/aXCoefsCalibration.length
        bX = bSumX/bXCoefsCalibration.length
        aY = aSumY/aYCoefsCalibration.length
        bY = bSumY/bYCoefsCalibration.length

        //console.log("++++++aX: " , aX)
        //console.log("++++++bX: " , bX)
        //console.log("++++++aY: " , aY)
        //console.log("++++++bY: " , bY)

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
            let errorcode = DatabaseHandler.insertProjectImage(filename, projectId, exposure, gain, voltage, current, -1, -1, 0,"",1,1,1,userid)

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
            btnStopCamera1.loading = true
        }

        function onSignalStitchDone() {
            btnStopCamera1.loading = false
            GCUHandler.stop()
            RealtimeImageProvider.stopCamera();
        }
        function onSignalStitchStop() {
            btnStopCamera1.loading = false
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
            if(CCUHandler.isDoorOpen()) doorOpen = true;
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
        // ha unicomp
        GCUHandler.stop()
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
        let exposure = RealtimeImageProvider.getExposure() / 1000
        let gain = RealtimeImageProvider.getGain()


        RealtimeImageProvider.setNormalization(false, projectId)
        RealtimeImageProvider.setHistogramEqualization(false)
        RealtimeImageProvider.setCalibrationMode(false)
        RealtimeImageProvider.setInvert(false)
        RealtimeImageProvider.setSharpening(false)
        RealtimeImageProvider.setMedianImage(1)
        RealtimeImageProvider.setLevel(1,1,(bitDepth === 16)?65535:255)

        //VisibleImageProvider.startCamera()

        //disable ccu watchdog
        CCUHandler.setWD(false);

        // update the door state
        doorOpen = isDoorOpen

        // update the state of object
        spinBoxMoveObject.inputValue1 =objectX
        spinBoxMoveObject.inputValue2 = objectY
        CCUHandler.homing()


        GCUHandler.setLoggingMode(11);

        if(RealtimeImageProvider.getCameraMode() === 1 ){

            btnCamera1.updatePressed(true)
        }
        else{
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

    }


    ScrollBar {
        id: vbar
        hoverEnabled: true
        active: hovered || pressed
        orientation: Qt.Vertical
        size: locationController.height / mainColumn.height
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
                            widthButton : parent.width/2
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
                                    GCUHandler.setCurrent(650)
                                    GCUHandler.setVoltage(75)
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
                        Rectangle{
                            width: parent.width/2; height: parent.height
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
                                        console.log("pressed")
                                        RealtimeImageProvider.startCamera();

                                        let detectortype=RealtimeImageProvider.getDetectorType()
                                        let gainValue = (!detectortype) ? 5 : 5*7
                                        RealtimeImageProvider.setGain(gainValue)

                                        RealtimeImageProvider.setExposure(3000 * 1000)
                                    }
                                    else {
                                        console.log("unpressed")
                                        RealtimeImageProvider.stopCamera();
                                    }
                                }
                            }

                            Connections {
                                target: CCUHandler
                                onSignalStitchStart: function (cols,rows) {
                                    btnStopCamera1.loading = true
                                }

                                onSignalStitchDone: function() {
                                    btnStopCamera1.loading = false
                                    GCUHandler.stop()
                                    RealtimeImageProvider.stopCamera();
                                }
                                onSignalStitchStop: function() {
                                    btnStopCamera1.loading = false
                                    GCUHandler.stop()
                                    RealtimeImageProvider.stopCamera();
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
                            spinBoxMoveObject.step = 1*10
                        }
                        onBtnClickedcm: function() {
                            spinBoxMoveObject.step = 10*10
                        }
                        onBtnClicked10cm: function() {
                            spinBoxMoveObject.step = 100*10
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
                            // check whether if the motors are initiallized or not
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
                        id: btnHoming
                        widthButton : (parent.width-parent.spacing)
                        heightButton : Screen.height*0.037037 //40
                        fontPointSize : Screen.width*0.00625 //12
                        textButton : "هومینگ"
                        onBtnClicked: {
                            CCUHandler.homing()
                        }

                        Connections {
                            target: CCUHandler
                            function onSignalHomingDone() {
                            }
                        }
                    }
                }


                states: [
                    State {
                        name: "open"
                        PropertyChanges { target: boxContents4; opacity: 1  }
                        PropertyChanges { target: boxContents4; visible: true  }
                    },
                    State {
                        name: "close"
                        PropertyChanges { target: boxContents4; opacity: 0  }
                        PropertyChanges { target: boxContents4; visible: false  }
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
                width: parent.width ; height: Screen.height*0.2175 //235
                anchors.horizontalCenter:  parent.horizontalCenter

                color: "transparent"
                Desk {
                    property int mycurrentFrameNumber: 0
                    id:desk
                    width: Screen.width*0.1041 //200
                    height: Screen.height*0.2175 //235
                    anchors.centerIn: parent
                    imagesource: "image://VisibleImageProvider/table/" + desk.mycurrentFrameNumber

                    Connections {
                        target: CCUHandler
                        function onSignalUpdateObjectMoveX(x) {
                            let aX = CCUHandler.getAX()
                            let bX = CCUHandler.getBX()
                            let deskX = aX*x + bX
                            desk.movetargetX(deskX)
                        }

                        function onSignalUpdateObjectMoveY(y) {
                            let aY = CCUHandler.getAY()
                            let bY = CCUHandler.getBY()
                            let deskY = aY*y + bY
                            desk.movetargetY(deskY)
                        }

                        function onSignalHomingDone() {
                            ArmanClass.notify("Success", "دستگاه آماده حرکت می باشد")
                            VisibleImageProvider.captureTable()
                            desk.changeMagnification(CCUHandler.getMagnification());
                        }

                        function onSignalUpdateMagnification(mag) {
                            desk.changeMagnification(mag)
                        }
                    }

                    Connections {
                        target: VisibleImageProvider
                        function onSignalNewTableReady() {
                            desk.mycurrentFrameNumber += 1
                        }
                    }

                    Connections {
                        target: desk
                        function onMove(prevX, prevY, x, y) {
                            // check whether if the motors are initiallized or not
                            if(!CCUHandler.isHomingDone())
                            {
                                ArmanClass.notify("Warning", "سامانه در حال حرکت به موقعیت اولیه است\nلطفا صبر کنید")
                                spinBoxTilt.increaseFailed()
                                return
                            }

                            let aX = CCUHandler.getAX()
                            let bX = CCUHandler.getBX()
                            let aY = CCUHandler.getAY()
                            let bY = CCUHandler.getBY()

                            let newX = (x-bX)/aX
                            let newY = (y-bY)/aY

                            xprim.text = x
                            yprim.text = y


                            // send x and y to ccu
                            let isDone = false
                            isDone = CCUHandler.moveObjectY(newY)
                            if(isDone === false)
                            {
                                ArmanClass.notify("Error", "سامانه قادر به حرکت شی نمی باشد")
                                desk.movetarget(prevX, prevY)
                                return
                            }

                            isDone = CCUHandler.moveObjectX(newX)
                            if(isDone === false)
                            {
                                ArmanClass.notify("Error", "سامانه قادر به حرکت شی نمی باشد")
                                desk.movetarget(prevX, prevY)
                                return
                            }
                        }
                    }
                }
            }

            Rectangle{//Divider
                width: parent.width
                height: Screen.height*0.000925 + 1 //1
                color: MyStyle.colorPrimaryLight
                opacity: 0.2
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                width: parent.width
                height: textStateXMin.height
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "پارامتر ها با اندیس پرایم مربوط به لوکیشن بر مبنای پیکسل است"
                color: MyStyle.colorText
            }


            Row{
                width: parent.width
                Text {
                    width: parent.width/4
                    height: textStateXMin.height
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "X':"
                    color: MyStyle.colorText
                }
                Text {
                    id : xprim
                    width: parent.width/4
                    height: textStateXMin.height
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "0"
                    color: MyStyle.colorText
                }

                Text {
                    width: parent.width/4
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: Screen.width*0.00833 //16
                    text : "Y':"
                    color: MyStyle.colorText
                }
                Text {
                    id : yprim
                    width: parent.width/4
                    height: textStateXMin.height
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "0"
                    color: MyStyle.colorText
                }
            }

            Row{
                width: parent.width
                Text {
                    width: parent.width/8
                    height: textStateXMin.height
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "X0:"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : x0
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }

                Text {
                    width: parent.width/8
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: Screen.width*0.00833 //16
                    text : "Y0:"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : y0
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }
                Text {
                    width: parent.width/8
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: Screen.width*0.00833 //16
                    text : "X0':"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : xp0
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }
                Text {
                    width: parent.width/8
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: Screen.width*0.00833 //16
                    text : "Y0':"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : yp0
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }
            }

            Row{
                width: parent.width
                Text {
                    width: parent.width/8
                    height: textStateXMin.height
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "X0:"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : x1
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }

                Text {
                    width: parent.width/8
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: Screen.width*0.00833 //16
                    text : "Y1:"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : y1
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }
                Text {
                    width: parent.width/8
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: Screen.width*0.00833 //16
                    text : "X1':"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : xp1
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }
                Text {
                    width: parent.width/8
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: Screen.width*0.00833 //16
                    text : "Y1':"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : yp1
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }
            }

            Row{
                width: parent.width
                Text {
                    width: parent.width/8
                    height: textStateXMin.height
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "X2:"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : x2
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }

                Text {
                    width: parent.width/8
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: Screen.width*0.00833 //16
                    text : "Y2:"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : y2
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }
                Text {
                    width: parent.width/8
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: Screen.width*0.00833 //16
                    text : "X2':"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : xp2
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }
                Text {
                    width: parent.width/8
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: Screen.width*0.00833 //16
                    text : "Y2':"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : yp2
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }
            }

            Row{
                width: parent.width
                Text {
                    width: parent.width/8
                    height: textStateXMin.height
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "X3:"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : x3
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }

                Text {
                    width: parent.width/8
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: Screen.width*0.00833 //16
                    text : "Y3:"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : y3
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }
                Text {
                    width: parent.width/8
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: Screen.width*0.00833 //16
                    text : "X3':"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : xp3
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }
                Text {
                    width: parent.width/8
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: Screen.width*0.00833 //16
                    text : "Y3':"
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : yp3
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: ""
                    width: Screen.height*0.0333*1.4 //55
                    height: Screen.height*0.0333 //36
                }
            }

            Row{
                width: parent.width; height: Screen.height*0.037037 //40
                spacing: Screen.width*0.00416 //8
                MyButton{
                    id: calibration
                    widthButton : parent.width-parent.spacing
                    heightButton : Screen.height*0.037037 //40
                    fontPointSize : Screen.width*0.00625 //12
                    textButton : "کالیبریشن"
                    onBtnClicked: {
                        if ((x0.text !== "") && (y0.text !== "") && (xp0.text !== "") && (yp0.text !== "") &&
                            (x1.text !== "") && (y1.text !== "") && (xp1.text !== "") && (yp1.text !== "") &&
                            (x2.text !== "") && (y2.text !== "") && (xp2.text !== "") && (yp2.text !== "") &&
                            (x3.text !== "") && (y3.text !== "") && (xp3.text !== "") && (yp3.text !== "")) {

                           locationCalibration(parseInt(x0.text,10)  , parseInt(x1.text,10)  , parseInt(x2.text,10)  , parseInt(x3.text,10) ,
                                               parseInt(y0.text,10)  , parseInt(y1.text,10)  , parseInt(y2.text,10)  , parseInt(y3.text,10) ,
                                               parseInt(xp0.text,10) , parseInt(xp1.text,10) , parseInt(xp2.text,10) , parseInt(xp3.text,10) ,
                                               parseInt(yp0.text,10) , parseInt(yp1.text,10) , parseInt(yp2.text,10) , parseInt(yp3.text,10))


                            let result=DatabaseHandler.updateLocationcoefCalibration(0,0,0,0,0,0,aX,bX,aY,bY);
                            if(result===-1)
                                ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۴۶)")

                            CCUHandler.homing()

                        } else {
                            ArmanClass.notify("Error", "برای کالیبریشن نیاز است تمام ۱۶ پارامتر وارد شود")
                            return
                        }
                    }
                }
            }
        }
    }
}
