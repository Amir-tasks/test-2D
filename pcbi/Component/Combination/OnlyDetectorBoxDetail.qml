import QtQuick 2.15
import QtCharts 2.3
import QtQuick.Controls 2.5
import QtQuick.Controls.Material 2.3
import QtQuick.Layouts 1.3
import QtQuick.Window 2.15
import "qrc:/Component/Base"
import "qrc:/"

Rectangle {
    color: MyStyle.colorBackground
    radius: Screen.width*0.00208 //4
    anchors.leftMargin: Screen.width*0.00416 //8
    anchors.topMargin: Screen.height*0.0074 //8
    id: boxDetail
    property int heightBox: Screen.height*0.03888 //42
    property int heightButton: Screen.height*0.04444 //48
    property real detectorTemprature: 0.0

    property int status_unicomp: GCUHandler.getStatusUnicomp()
    property string sourceType: (GCUHandler.getSourceType() === "") ? "AMF" : GCUHandler.getSourceType()
    property int bitDepth: ArmanClass.getBitDepth()
    property var valid1 : IntValidator { bottom:0; top: 2000}
    property var valid2 : IntValidator { bottom:2000; top: 4000}
    property int projectId
    property string projectName: (ArmanClass.getPname() === "") ? "P103" : ArmanClass.getPname()
    property bool averageImaging: false
    property bool contrast: false
    property int countAverageImaging: 0

    function arr(x){
        var pointss = new Array
        for (var i = 0; i < x; i++) {
            pointss[i] = i
        }
        return pointss
    }

    Timer {
        interval: 1000
        running: true;
        repeat: true
        triggeredOnStart: true
        onTriggered:{
            detectorTemprature = RealtimeImageProvider.getTemprature()
        }
    }


    Connections {
        target: GCUHandler
        onSignalUpdateUnicompStatus: function(status , voltage , current) {
            status_unicomp = status
        }
    }

    Connections {
        target: CCUHandler
        onSignalTaskDone: function(x, y) {
            textfieldValueLowerLimit.text = RealtimeImageProvider.getLevelMin()
            textfieldValueUpperLimit.text = RealtimeImageProvider.getLevelMax()
        }
    }


    Column {
        id:  mainColumn
        width: parent.width - Screen.width*0.01666 //32
        spacing: Screen.height*0.01481 //16
        rightPadding: Screen.width*0.0083 //16
        leftPadding: Screen.width*0.0083 //16
        topPadding: Screen.height*0.01481 //16
        bottomPadding: Screen.height*0.01481 //16

        Column{
            width: parent.width
            spacing: Screen.height*0.0074 //8
            Row{
                height: Screen.height*0.01851 //20
                width: parent.width
                layoutDirection: Qt.RightToLeft
                spacing: Screen.width*0.0041 //8
                Text {
                    id: titleDetectorTemperature
                    text: "دمای آشکارساز :"
                    font.styleName: "Medium"
                    font.pointSize: Screen.width*0.005729 //11
                    color: MyStyle.colorWarning
                }
                Text {
                    id: txtDetectorTemprature
                    text: `${Math.floor(detectorTemprature)} درجه سانتی گراد`
                    font.styleName: "Medium"
                    font.pointSize: Screen.width*0.005729 //11
                    color: MyStyle.colorWarning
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
                    id: txtTitle4
                    text: "پیش پردازش"
                    color : MyStyle.colorText
                    anchors.right: parent.right
                    anchors.rightMargin: Screen.width*0.0041 //8
                    anchors.verticalCenter: parent.verticalCenter
                }

                MyIcon {
                    id: iconAccordion4
                    sourceIcon: "qrc:/icons/down.svg"
                    sizeIcon: Screen.width*0.0083 //16
                    anchors.left: parent.left
                    anchors.leftMargin: Screen.width*0.0041 //8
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
                spacing: Screen.height*0.0074 //8
                visible: false
                opacity: 0
                state: "open"
                Rectangle{
                    id: bgTakingPicturesGainOffset1
                    width: parent.width; height: heightButton - Screen.height*0.02222 //24
                    color: "transparent"
                    Row{
                        anchors.fill: parent
                        Rectangle{
                            id: bgTakingPicturesOffset1
                            width: parent.width/2; height: parent.height
                            color: "transparent"
                            MyButton{
                                id: btnTakingPicturesOffset1
                                widthButton : parent.width - Screen.width*0.0041 //8
                                heightButton : parent.height
                                textButton : "عکسبرداری Offset"
                                anchors.left: parent.left; /*anchors.leftMargin: 16*/
                                anchors.verticalCenter: parent.verticalCenter
                                fontPointSize : Screen.width*0.00625 //12
                                onBtnClicked : function() {
                                    if (sourceType === "AMF") {
                                        if(GCUHandler.getMode() === 1)
                                        {
                                            ArmanClass.notify("Error", "لطفا تابش ایکس را خاموش نمایید\nبرای عکسبرداری Offset  نیاز است که تابش ایکس غیرفعال باشد")
                                            return
                                        }
                                    } else if (sourceType === "UNICOMP") {
                                        if(GCUHandler.getStatusUnicomp() === 3)
                                        {
                                            ArmanClass.notify("Error", "لطفا تابش ایکس را خاموش نمایید\nبرای عکسبرداری Offset  نیاز است که تابش ایکس غیرفعال باشد")
                                            return
                                        }
                                    }

                                    if(GCUHandler.getMode() === 1 || GCUHandler.getStatusUnicomp() === 3)
                                    {
                                        ArmanClass.notify("Error", "لطفا تابش ایکس را خاموش نمایید\nبرای عکسبرداری Offset  نیاز است که تابش ایکس غیرفعال باشد")
                                        return
                                    }

                                    if(RealtimeImageProvider.getCameraMode() === 0)
                                    {
                                        ArmanClass.notify("Error", "لطفا آشکارساز را فعال نمایید")
                                        return
                                    }
                                    if(RealtimeImageProvider.captureOffset(projectId)) ArmanClass.notify("Error", "تصویربرداری Offset با خطا مواجه شد")
                                    else ArmanClass.notify("Success", "تصویربرداری Offset با موفقیت انجام شد")
                                }
                            }
                        }
                        Rectangle{
                            id: bgTakingPicturesGain1
                            width: parent.width/2; height: parent.height
                            color: "transparent"
                            MyButton{
                                id: btnTakingPicturesGain1
                                widthButton : parent.width - Screen.width*0.0041 //8
                                heightButton : parent.height
                                textButton : "Gain عکسبرداری"
                                anchors.right: parent.right; /*anchors.rightMargin: 16*/
                                anchors.verticalCenter: parent.verticalCenter
                                fontPointSize : Screen.width*0.00625 //12
                                onBtnClicked : function() {
                                    if (sourceType === "AMF") {
                                        if(GCUHandler.getMode() === 0)
                                        {
                                            ArmanClass.notify("Error", "لطفا تابش ایکس را روشن نمایید\nبرای عکسبرداری Gain  نیاز است که تابش ایکس فعال باشد")
                                            return
                                        }
                                    } else if (sourceType === "UNICOMP") {
                                        if(GCUHandler.getStatusUnicomp() !== 3)
                                        {
                                            ArmanClass.notify("Error", "لطفا تابش ایکس را روشن نمایید\nبرای عکسبرداری Gain  نیاز است که تابش ایکس فعال باشد")
                                            return
                                        }
                                    }

                                    if(RealtimeImageProvider.getCameraMode() === 0)
                                    {
                                        ArmanClass.notify("Error", "لطفا آشکارساز را فعال نمایید")
                                        return
                                    }

                                    if(RealtimeImageProvider.captureGain(projectId)) ArmanClass.notify("Error", "تصویربرداری Gain با خطا مواجه شد")
                                    else ArmanClass.notify("Success", "تصویربرداری Gain با موفقیت انجام شد")

                                }
                            }
                        }
                    }
                }



                Column{
                    width: parent.width
                    height: Screen.height*0.02962 + 17*Screen.height*0.00625
                    Rectangle{
                        width: parent.width*3/5; height: Screen.height*0.02962 //32
                        color: "transparent"

                        Switch {
                            text: "Normalization Image"
                            onClicked: function() {
                                // validate if switch turn to true
                                if(checked === true)
                                {
                                    if(!FileHandler.isGainExists(projectId))
                                    {
                                        ArmanClass.notify("Error", "تصویر Gain پیدا نشد\nلطفا ابتدا عکسبرداری Gain را انجام دهید")
                                        checked = false
                                        return;
                                    }

                                    if(!FileHandler.isOffsetExists(projectId))
                                    {
                                        ArmanClass.notify("Error", "تصویر Offset پیدا نشد\nلطفا ابتدا عکسبرداری Offset را انجام دهید")
                                        checked = false
                                        return;
                                    }
                                }

                                let isDone = RealtimeImageProvider.setNormalization(checked, projectId)
                                if(!isDone)
                                {
                                    ArmanClass.notify("Error", "خطا در تنظیمات نرمالایز تصویر")
                                    checked = !checked
                                    return
                                }
                            }
                        }
                    }

                    Rectangle{
                        width: parent.width*2/5; height: Screen.height*0.02962 //32
                        color: "transparent"

                        Switch {
                            text: "Sharpening"
                            onClicked: {
                                RealtimeImageProvider.setSharpening(checked)
                            }
                        }
                    }

                    Rectangle{
                        width: parent.width*2/5; height: Screen.height*0.02962 //32
                        color: "transparent"
                        Switch {
                            checked: /*(projectName == "FS") ? true :*/ false
                            text: "Image Inversion" //"Histogram Equalization"
                            onClicked: {
                                RealtimeImageProvider.setInvert(checked) //setHistogramEqualization(checked)
                            }
                        }
                    }

                    Rectangle{
                        width: parent.width; height: Screen.height*0.02962 //32
                        color: "transparent"
                        Row{
                            anchors.fill: parent
                            Rectangle{
                                width: parent.width/2
                                height: parent.height
                                color: "transparent"
                                Switch {
                                    text: "Average Imaging" //"Histogram Equalization"
                                    onClicked: {
                                        averageImaging = checked
                                    }
                                }
                            }
                            Rectangle{
                                visible: averageImaging
                                enabled: averageImaging
                                width: parent.width/4
                                height: parent.height
                                color: "transparent"
                                MyTextField{
                                    id : textFieldAverageImaging
                                    width: Screen.height*0.0333 //36
                                    height: Screen.height*0.0333 //36
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.right: parent.right
                                    anchors.leftMargin: Screen.width*0.004166 //8
                                    validator: RegExpValidator { regExp: /[0-9]+/ }
                                    onTextEdited:{
                                        countAverageImaging = textFieldAverageImaging.text
                                    }
                                }
                            }
                            Rectangle{
                                visible: averageImaging
                                enabled: averageImaging
                                width: parent.width/4
                                height: parent.height
                                color: "transparent"
                                Text {
                                    text: qsTr("تعداد تصویر‌ : ")
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.rightMargin: Screen.width*0.01041 //20
                                    font.styleName: "Medium"
                                    color: MyStyle.colorText
                                    font.pointSize: Screen.width*0.00625 //12
                                }
                            }
                        }
                    }

                    Rectangle{
                        width: parent.width; height: Screen.height*0.02962 //32
                        color: "transparent"
                        Row{
                            anchors.fill: parent
                            Rectangle{
                                width: parent.width/2
                                height: parent.height
                                color: "transparent"
                                Switch {
                                    text: "Contrast"
                                    onClicked: {
                                        contrast = checked
                                    }
                                }
                            }
                            Rectangle{
                                visible: contrast
                                enabled: contrast
                                width: parent.width/4
                                height: parent.height
                                color: "transparent"
                                MyTextField{
                                    id : textFieldContrast
                                    width: Screen.height*0.0333 //36
                                    height: Screen.height*0.0333 //36
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.right: parent.right
                                    anchors.leftMargin: Screen.width*0.004166 //8
                                    validator: RegExpValidator { regExp: /[0-9]+/ }
                                    onTextEdited:{
                                        RealtimeImageProvider.setContrast(textFieldContrast.text)
                                    }
                                }
                            }
                            Rectangle{
                                visible: contrast
                                enabled: contrast
                                width: parent.width/4
                                height: parent.height
                                color: "transparent"
                                Text {
                                    text: qsTr("کنتراست : ")
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.rightMargin: Screen.width*0.01041 //20
                                    font.styleName: "Medium"
                                    color: MyStyle.colorText
                                    font.pointSize: Screen.width*0.00625 //12
                                }
                            }
                        }
                    }
                }

                Row{
                    width: parent.width;
                    height: Screen.height*0.05185 //56

                    Text {
                        id: medianText
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        font.styleName: "Medium"
                        text: "Median :"
                        rightPadding: Screen.width*0.0052//10
                        anchors{
                            verticalCenter: parent.verticalCenter

                        }
                    }

                    Row{
                        width: parent.width
                        height: Screen.height*0.05925 //64
                        spacing: Screen.width*0.0083 //16
                        anchors{
                            verticalCenter: parent.verticalCenter
                        }

                        SegmentControlMedian{
                            width: Screen.width*0.1375 //264
                            widthSegmentControl: Screen.width*0.1375 //264
                            anchors.verticalCenter: parent.verticalCenter

                            onBtnClick: function(m) {
                                RealtimeImageProvider.setMedianImage(m)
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
                height: Screen.width*0.00092 +1
                color: MyStyle.colorPrimaryLight
                opacity: 0.2
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }

        Column {
            width: parent.width
            spacing: Screen.height*0.00625 //12
            Rectangle{
                id: bgChart
                width: parent.width; height: (bitDepth === 16 ) ? parent.width/2.5 : parent.width/1.25
                color: "white"

                Image {
                    property int currentFrameNumber : -1;
                    id: histoImage
                    width: parent.width ; height: parent.height
                    fillMode: Image.PreserveAspectFit
                    source: (currentFrameNumber === -1 )?  "qrc:/Images/BgHistogram.png" :"image://RealtimeImageProvider/histo/" + histoImage.currentFrameNumber
                    anchors.centerIn: parent


                    Connections {
                        target: RealtimeImageProvider
                        onSignalNewFrameReady: {
                            histoImage.currentFrameNumber += 1
                            //console.log("onSignalNewFrameReady for image", histoImage.currentFrameNumber);
                            //rect.currentFrameNumber++;
                        }
                    }
                }
            }

            Row{
                width: parent.width
                height: Screen.height*0.04444 //48
                LevelRangebar {
                    id : rangeValueGamma
                    width: parent.width
                    anchors.verticalCenter: parent.verticalCenter
                    from: 1
                    to: (bitDepth === 16 ) ? 65535 : 255
                    onValuesChanged: function(valueLowerLimit, pointerValue , valueUpperLimit) {

                        RealtimeImageProvider.setLevel(valueLowerLimit, pointerValue, valueUpperLimit)
                    }
                }
            }
            Row{
                width: parent.width
                height: Screen.height*0.0333 //36
                spacing: (parent.width - Screen.width*0.1453 /* 96*3 */)/2
                MyTextField{
                    id: textfieldValueLowerLimit
                    validator: RegExpValidator { regExp: /[0-9A-F]+/ }
                    text: rangeValueGamma.valueLowerLimit
                    width: Screen.width*0.05 //96
                    height: Screen.height*0.03333 //36

                    onEditingFinished: {
                        if (textfieldValueLowerLimit.text < rangeValueGamma.from){
                            textfieldValueLowerLimit.text = rangeValueGamma.from
                            rangeValueGamma.valueLowerLimit = rangeValueGamma.from
                        }
                        if(rangeValueGamma.from <= textfieldValueLowerLimit.text <= rangeValueGamma.pointerValue){
                            rangeValueGamma.valueLowerLimit = textfieldValueLowerLimit.text
                        }
                        if(textfieldValueLowerLimit.text > rangeValueGamma.pointerValue){
                            textfieldValueLowerLimit.text = rangeValueGamma.pointerValue
                            rangeValueGamma.valueLowerLimit = rangeValueGamma.pointerValue
                        }
                    }
                }
                MyTextField{
                    id: textfieldValueGamma
                    validator: RegExpValidator { regExp: /[0-9A-F]+/ }
                    text: rangeValueGamma.valueGama
                    width: Screen.width*0.05 //96
                    height: Screen.height*0.03333 //36
                    onEditingFinished: {

                        if (textfieldValueGamma.text < 0){
                            rangeValueGamma.pointerValue = rangeValueGamma.valueUpperLimit
                            rangeValueGamma.valueGama = 0
                        }

                        if(0 <= textfieldValueGamma.text <= 10){
                            rangeValueGamma.valueGama = textfieldValueGamma.text
                            let coef = (bitDepth === 16) ? 65535 : 255
                            rangeValueGamma.pointerValue = (((((Math.log((rangeValueGamma.valueGama+0.128)/10.128))/(Math.log(Math.E)))/-0.01714)/coef*(rangeValueGamma.valueUpperLimit-rangeValueGamma.valueLowerLimit))+rangeValueGamma.valueLowerLimit).toFixed(2)
                        }

                        if(textfieldValueUpperLimit.text > rangeValueGamma.to){
                            textfieldValueUpperLimit.text = rangeValueGamma.to
                            rangeValueGamma.valueUpperLimit = rangeValueGamma.to
                        }

                        if(textfieldValueGamma.text > 10){
                            rangeValueGamma.valueGama = 10
                            rangeValueGamma.pointerValue = rangeValueGamma.valueLowerLimit
                        }
                    }
                }
                MyTextField{
                    id: textfieldValueUpperLimit
                    validator: RegExpValidator { regExp: /[0-9A-F]+/ }
                    text: rangeValueGamma.valueUpperLimit
                    width: Screen.width*0.05 //96
                    height: Screen.height*0.03333 //36
                    onEditingFinished: {
                        if (textfieldValueUpperLimit.text < rangeValueGamma.pointerValue){
                            textfieldValueUpperLimit.text = rangeValueGamma.pointerValue
                            rangeValueGamma.valueUpperLimit = rangeValueGamma.pointerValue
                        }
                        if(rangeValueGamma.pointerValue <= textfieldValueUpperLimit.text <= rangeValueGamma.to){
                            rangeValueGamma.valueUpperLimit = textfieldValueUpperLimit.text
                        }
                        if(textfieldValueUpperLimit.text > rangeValueGamma.to){
                            textfieldValueUpperLimit.text = rangeValueGamma.to
                            rangeValueGamma.valueUpperLimit = rangeValueGamma.to
                        }
                    }
                }
            }
        }
    }
}



