import QtQuick 2.9
import QtQuick.Window 2.15
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.3
import QtCharts 2.3
import "qrc:/Component/Base"
import "qrc:/"
import "../Base"

Popup {
    signal nextimage()
    signal previousimage()
    signal updateListImageGallery
    property int isvisibleimage:0
    property int maxtablesize:10
    property int index
    property int imageId
    property int projectId
    property string filename
    property string label
    property int nofparts
    property int nofrows
    property int nofcols
    property var labelList
    property string lastlabel
    property int lastnofparts
    property string lastserial
    property int lastnofrows
    property int lastnofcols
    property var lastlabelList
    property string help_file_path:"file:///usr/share/amf/pcbi/p10x/"+ArmanClass.getPname().toLowerCase()+"/imageviewer.pdf"
    property int bitDepth: ArmanClass.getBitDepth()
    property int coef : 255//(bitDepth === 16) ? 65535 : 255
    Keys.forwardTo: serialNoStart
    id: popupSelectImage
    height: Screen.height*7/8
    width: Screen.width*4/5
    anchors.centerIn: Overlay.overlay
    modal: true
    focus: true
    closePolicy : Popup.NoAutoClose

    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }

    Component.onCompleted: {
        labelBox.visible = true
        sliderBox.visible = false ; levelBox.visible = false ; colorMapBox.visible = false ; advanceBox.visible = false

    }

    function incstring(oldvalue,count){
        var newvalue=parseInt(oldvalue)
        newvalue+=count
        newvalue=(''+newvalue).padStart(oldvalue.length,'0')
        return newvalue
    }

    function initall() {
        var n=(labelList)?labelList.length:0
        var m=(lastlabelList)?lastlabelList.length:0
        numberOfParts.inputValue=(n>0 || m===0 )?nofparts:lastnofparts
        numberOfCols.inputValue=(n>0 || m===0)?nofcols:lastnofcols
        numberOfRows.inputValue=(n>0 || m===0)?nofrows:lastnofrows
        labelText.text=(n>0 || m===0)?label:lastlabel
        labelGrid.redraw()
        labelGrid.initgrid()
        preview.text=""
    }

    function reset() {
        sliderContrast.pointerValue = 0;
        sliderMedian.pointerValue = 1;
        sliderBrightness.pointerValue = 0;

        // reset the sharpness component
        sliderSharpnessAmount.pointerValue = 0
        sliderSharpnessRadius.pointerValue = 0
    }
    onOpened: {
        initall()
    }
    Rectangle{
        id: bgPopup
        anchors.fill: parent
        width: parent.width
        height: parent.width
        color: "transparent"

        Column{
            anchors.fill: parent
            width: parent.width
            spacing: Screen.height*0.0111 //12

            Row{
                width: parent.width
                layoutDirection: Qt.RightToLeft
                spacing: Screen.width*0.00833 //16
                height: Screen.height*0.0444 //48

                MyButton{
                    id: btnClearAll
                    widthButton : Screen.width*0.0625 //120
                    heightButton : Screen.height*0.0444 //48
                    textButton : "شروع دوباره"
                    fontPointSize: Screen.width*0.00625 //12
                    anchors.verticalCenter: parent.verticalCenter
                    onBtnClicked :{
                        ImageProcessingProvider.firstStep()
                    }
                }
                MyButton{
                    id: btnRedo
                    widthButton: Screen.width*0.0218 //42
                    heightButton: Screen.height*0.03888 //42
                    anchors.verticalCenter: parent.verticalCenter
                    sourceIcon : "qrc:/icons/redo.svg"
                    onBtnClicked: function() {
                        ImageProcessingProvider.nextStep()
                    }
                }
                MyButton{
                    id: btnUndo
                    widthButton: Screen.width*0.0218 //42
                    heightButton: Screen.height*0.03888 //42
                    anchors.verticalCenter: parent.verticalCenter
                    sourceIcon : "qrc:/icons/undo.svg"
                    onBtnClicked: function() {
                        ImageProcessingProvider.previousStep()

                    }
                }

                Row{
                    height: Screen.height*0.0444 //48
                    spacing: Screen.width *0.19
                    padding: Screen.width *0.42
                    anchors.leftMargin: Screen.width*0.00833 //16
                    MyIcon{
                        sourceIcon: "qrc:/icons/help-circle.svg"
                        colorIcon: MyStyle.colorPrimary
                        sizeIcon: Screen.width*0.01875//36
                        anchors.top: parent.top
                        MouseArea{
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Qt.openUrlExternally(help_file_path)
                        }
                    }
                    Text {
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorPrimaryLight
                        font.styleName: "Medium"
                        font.bold: true
                        text: "id : "+imageId
                        anchors.bottom: parent.bottom
                    }
                }
            }

            Rectangle{ //Divider
                width: parent.width; height: 1 + Screen.height*0.000925 //1
                opacity: 0.3
                color: MyStyle.colorPrimaryLight
            }

            Row{
                width: parent.width
                height: parent.height -  Screen.height*0.15740 //170

                Rectangle {
                    id: selectedPhoto
                    width: parent.height+Screen.height*0.09259 /*100*/
                    height: parent.height
                    ImageViewer{
                        id: imageViewerSelected
                        property int currentFrameNumber;
                        spacingToolBar : Screen.width*0.00833 //16

                        Connections {
                            target: ImageProcessingProvider

                            onSignalProcessImage: function() {
                                console.log("onSignalProcessImage - switch to temp image")
                                imageViewerSelected.currentFrameNumber += 1
                                imageViewerSelected.imagesource = "image://ImageProcessingProvider/temp-image/" + imageViewerSelected.currentFrameNumber

                            }

                            onSignalUpdateStep: function() {
                                console.log("onSignalUpdateStep - switch to image")
                                imageViewerSelected.currentFrameNumber += 1
                                imageViewerSelected.imagesource = "image://ImageProcessingProvider/image/" + imageViewerSelected.currentFrameNumber
                                imageViewerSelected.fitToScreen()

                            }
                        }
                    }
                }

                Rectangle{
                    width: parent.width - (parent.height+100)
                    height: parent.height
                    color: "transparent"

                    Column{
                        width: parent.width-Screen.width*0.00833 //16
                        spacing: Screen.height*0.0074 //8
                        anchors{
                            right: parent.right
                        }

                        SegmentControl{
                            id: segment
                            widthSegmentControl: parent.width
                            heightSegmentControl: Screen.height*0.03888 //42
                            onBtnClickedBrightness: {
                                if(sliderBox.visible == false){
                                    sliderBox.visible = true
                                    levelBox.visible = false
                                    colorMapBox.visible = false
                                    labelBox.visible = false
                                    advanceBox.visible = false
                                }
                            }
                            onBtnClickedLevel: {
                                if(levelBox.visible == false){
                                    levelBox.visible = true
                                    sliderBox.visible = false
                                    colorMapBox.visible = false
                                    labelBox.visible = false
                                    advanceBox.visible = false
                                }
                            }
                            onBtnClickedColorMap: {
                                if(colorMapBox.visible == false){
                                    colorMapBox.visible = true
                                    sliderBox.visible = false
                                    levelBox.visible = false
                                    labelBox.visible = false
                                    advanceBox.visible = false
                                }
                            }
                            onBtnClickedLabel: {
                                if(labelBox.visible == false){
                                    labelBox.visible = true
                                    sliderBox.visible = false
                                    levelBox.visible = false
                                    colorMapBox.visible = false
                                    advanceBox.visible = false
                                }
                            }
                            onBtnClickedadvanceEditor: {
                                if(advanceBox.visible == false){
                                    advanceBox.visible = true
                                    sliderBox.visible = false
                                    levelBox.visible = false
                                    colorMapBox.visible = false
                                    labelBox.visible = false
                                }
                            }
                        }

                        Rectangle{
                            width: parent.width
                            height: popupSelectImage.height - Screen.height*0.15740 /*170*/ - segment.height - switchShoeEdgeImage.height - Screen.height*0.05925 //64
                            color:"transparent"
                            border.width: Screen.width*0.00104 //2
                            border.color: MyStyle.colorPrimary
                            radius: Screen.width*0.004166 //8

                            Column {
                                id : sliderBox
                                visible: true
                                width: parent.width
                                anchors.top : parent.top
                                anchors.topMargin: Screen.height*0.0074 //8
                                anchors.right: parent.right
                                spacing: Screen.height*0.0111 //12

                                Row{
                                    width: parent.width
                                    height: Screen.height*0.05925 //64
                                    padding: Screen.height*0.01481 //16
                                    anchors.right: parent.right
                                    layoutDirection: Qt.RightToLeft
                                    Text {
                                        font.pointSize: Screen.width*0.00625 //12
                                        color: MyStyle.colorText
                                        font.styleName: "Medium"
                                        text: "کنتراست :"
                                        anchors{
                                            verticalCenter: parent.verticalCenter
                                            right: parent.right
                                            rightMargin: Screen.width*0.00833 //16
                                        }
                                    }
                                    Row{
                                        height: Screen.height*0.05925 //64
                                        spacing: Screen.width*0.00833 //16
                                        anchors{
                                            verticalCenter: parent.verticalCenter
                                            left: submitContrastBtn.right
                                            leftMargin: Screen.width*0.01666 //32
                                        }
                                        MyTextField{
                                            id: textfieldContrast
                                            implicitWidth: Screen.width*0.0333 //64
                                            height: Screen.height*0.0333 //36
                                            validator: RegExpValidator { regExp: /[0-9]+/ }
                                            text:  if (sliderContrast.pointerValue === 1) {1}
                                                   else if (sliderContrast.pointerValue === 2) {2}
                                                   else if (sliderContrast.pointerValue === 3) {3}
                                                   else if (sliderContrast.pointerValue === 4) {4}
                                                   else if (sliderContrast.pointerValue === 5) {5}
                                                   else if (sliderContrast.pointerValue === 6) {6}
                                                   else if (sliderContrast.pointerValue === 7) {7}
                                                   else if (sliderContrast.pointerValue === 8) {8}
                                                   else if (sliderContrast.pointerValue === 9) {9}
                                                   else if (sliderContrast.pointerValue === 10) {10}
                                                   else {1}
                                            anchors.verticalCenter: parent.verticalCenter
                                            onEditingFinished: {
                                                if (textfieldContrast.text <= 1) {sliderContrast.pointerValue = 1}
                                                else if (textfieldContrast.text === 2) {sliderContrast.pointerValue = 2}
                                                else if (textfieldContrast.text === 3) {sliderContrast.pointerValue = 3}
                                                else if (textfieldContrast.text === 4) {sliderContrast.pointerValue = 4}
                                                else if (textfieldContrast.text === 5) {sliderContrast.pointerValue = 5}
                                                else if (textfieldContrast.text === 5) {sliderContrast.pointerValue = 5}
                                                else if (textfieldContrast.text === 6) {sliderContrast.pointerValue = 6}
                                                else if (textfieldContrast.text === 7) {sliderContrast.pointerValue = 7}
                                                else if (textfieldContrast.text === 8) {sliderContrast.pointerValue = 8}
                                                else if (textfieldContrast.text === 9) {sliderContrast.pointerValue = 9}
                                                else if (textfieldContrast.text >= 10) {sliderContrast.pointerValue = 10}

                                                if(ImageProcessingProvider.getTempChannels() !== 1)
                                                {
                                                    ArmanClass.notify("error", "تصویر خاکستری نمی باشد")
                                                    return;
                                                }

                                                ImageProcessingProvider.setContrast(sliderContrast.pointerValue)
                                            }
                                        }
                                        MySlider{
                                            id: sliderContrast
                                            from: 0
                                            to: 10
                                            step:1
                                            pointerValue:0
                                            widthSlider: Screen.width*0.05208 //100
                                            height: Screen.height*0.0444 //48
                                            anchors.verticalCenter: parent.verticalCenter
                                            onValuesChanged: function(pointerValue)
                                            {
                                                if(ImageProcessingProvider.getTempChannels() !== 1)
                                                {
                                                    ArmanClass.notify("error", "تصویر خاکستری نمی باشد")
                                                    return;
                                                }

                                                ImageProcessingProvider.setContrast(pointerValue)
                                            }
                                        }
                                    }
                                    MyButton{
                                        id: submitContrastBtn
                                        widthButton : Screen.width*0.05 //96
                                        heightButton: Screen.height*0.03888 //42
                                        fontPointSize : Screen.width*0.00625 //12
                                        textButton: "ثبت"
                                        anchors{
                                            verticalCenter: parent.verticalCenter
                                            left: parent.left
                                            leftMargin: Screen.width*0.00833 //16
                                        }
                                        onBtnClicked: function() {
                                            ImageProcessingProvider.addStep()
                                            sliderContrast.pointerValue = 0
                                        }
                                    }
                                }

                                Rectangle{ //Divider
                                    width: parent.width - Screen.width*0.01666 //32
                                    height: 1 + Screen.height*0.000925 //1
                                    opacity: 0.3
                                    color: MyStyle.colorPrimaryLight
                                    anchors{
                                        right: parent.right
                                        rightMargin: Screen.width*0.00833 //16
                                    }
                                }

                                Row{
                                    width: parent.width
                                    height: Screen.height*0.05925 //64
                                    padding: Screen.width*0.00833 //16
                                    anchors.right: parent.right
                                    layoutDirection: Qt.RightToLeft
                                    Text {
                                        font.pointSize: Screen.width*0.00625 //12
                                        font.styleName: "Medium"
                                        text: "مدیان :"
                                        color: MyStyle.colorText
                                        anchors{
                                            right: parent.right
                                            verticalCenter: parent.verticalCenter
                                            rightMargin: Screen.width*0.00833 //16
                                        }
                                    }
                                    Row{
                                        height: Screen.height*0.05925 //64
                                        spacing: Screen.width*0.00833 //16
                                        anchors{
                                            verticalCenter: parent.verticalCenter
                                            left: submitMedianBtn.right
                                            leftMargin: Screen.width*0.01666 //32
                                        }
                                        MyTextField{
                                            id: textfieldMedian
                                            implicitWidth: Screen.width*0.0333 //64
                                            height: Screen.height*0.0333 //36
                                            validator: RegExpValidator { regExp: /[0-9]+/ }
                                            text:  if (sliderMedian.pointerValue === 1) {1}
                                                   else if (sliderMedian.pointerValue === 2) {3}
                                                   else if (sliderMedian.pointerValue === 3) {5}
                                                   else if (sliderMedian.pointerValue === 4) {7}
                                                   else if (sliderMedian.pointerValue === 5) {9}
                                            anchors.verticalCenter: parent.verticalCenter
                                            onEditingFinished: {
                                                if (textfieldMedian.text === 1) {sliderMedian.pointerValue = 1}
                                                else if (textfieldMedian.text < 1) {sliderMedian.pointerValue = 1}
                                                else if (textfieldMedian.text === 3) {sliderMedian.pointerValue = 2}
                                                else if (textfieldMedian.text === 5) {sliderMedian.pointerValue = 3}
                                                else if (textfieldMedian.text === 7) {sliderMedian.pointerValue = 4}
                                                else if (textfieldMedian.text === 9) {sliderMedian.pointerValue = 5}
                                                else if (textfieldMedian.text > 9) {sliderMedian.pointerValue = 5}

                                                if(ImageProcessingProvider.getTempChannels() !== 1)
                                                {
                                                    ArmanClass.notify("error", "تصویر خاکستری نمی باشد")
                                                    return;
                                                }

                                                ImageProcessingProvider.setMedian(sliderMedian.pointerValue)
                                            }
                                        }
                                        MySlider{
                                            id: sliderMedian
                                            from: 1
                                            to: 5
                                            pointerValue: 1
                                            widthSlider: Screen.width*0.05208 //100
                                            height: Screen.height*0.0444 //48
                                            anchors.verticalCenter: parent.verticalCenter
                                            onValuesChanged: function(pointerValue)
                                            {
                                                if(ImageProcessingProvider.getTempChannels() !== 1)
                                                {
                                                    ArmanClass.notify("error", "تصویر خاکستری نمی باشد")
                                                    return;
                                                }

                                                ImageProcessingProvider.setMedian(pointerValue)
                                            }
                                        }
                                    }
                                    MyButton{
                                        id: submitMedianBtn
                                        widthButton : Screen.width*0.05 //96
                                        heightButton: Screen.height*0.03888 //42
                                        fontPointSize : Screen.width*0.00625 //12
                                        textButton: "ثبت"
                                        anchors{
                                            verticalCenter: parent.verticalCenter
                                            left: parent.left
                                            leftMargin: Screen.width*0.00833 //16
                                        }
                                        onBtnClicked: function() {
                                            ImageProcessingProvider.addStep()
                                            sliderMedian.pointerValue = 1
                                        }
                                    }
                                }

                                Rectangle{ //Divider
                                    width: parent.width - Screen.width*0.01666 //32
                                    height: 1 + Screen.height*0.000925 //1
                                    opacity: 0.3
                                    color: MyStyle.colorPrimaryLight
                                    anchors{
                                        right: parent.right
                                        rightMargin: Screen.width*0.00833 //16
                                    }
                                }

                                Row{
                                    width: parent.width
                                    height: Screen.height*0.05925 //64
                                    padding: Screen.width*0.00833 //16
                                    anchors.right: parent.right
                                    layoutDirection: Qt.RightToLeft
                                    Text {
                                        font.pointSize: Screen.width*0.00625 //12
                                        font.styleName: "Medium"
                                        text: "روشنایی :"
                                        color: MyStyle.colorText
                                        anchors{
                                            right: parent.right
                                            verticalCenter: parent.verticalCenter
                                            rightMargin: Screen.width*0.00833 //16
                                        }
                                    }
                                    Row{
                                        height: Screen.height*0.05925 //64
                                        spacing: Screen.width*0.00833 //16
                                        anchors{
                                            verticalCenter: parent.verticalCenter
                                            left: submitBrightnessBtn.right
                                            leftMargin: Screen.width*0.01666 //32
                                        }
                                        MyTextField{
                                            id: textfieldBrightness
                                            implicitWidth: Screen.width*0.0333 //64
                                            height: Screen.height*0.0333 //36
                                            validator: RegExpValidator { regExp: /[0-9]+/ }
                                            text: sliderBrightness.pointerValue
                                            anchors{
                                                verticalCenter: parent.verticalCenter
                                            }
                                            onEditingFinished: {
                                                if(sliderBrightness.from <= textfieldBrightness.text <= sliderBrightness.to){
                                                    sliderBrightness.pointerValue = textfieldBrightness.text
                                                }
                                                if (sliderBrightness.to < textfieldBrightness.text){
                                                    sliderBrightness.pointerValue = sliderBrightness.to
                                                }
                                                if(textfieldBrightness.text < sliderBrightness.from){
                                                    sliderBrightness.pointerValue = sliderBrightness.from
                                                }
                                            }
                                        }
                                        MySlider{
                                            id: sliderBrightness
                                            from: 0
                                            to: 50
                                            step : 1
                                            pointerValue:0
                                            widthSlider: Screen.width*0.05208 //100
                                            height: Screen.height*0.0444 //48
                                            anchors{
                                                verticalCenter: parent.verticalCenter
                                            }
                                            onValuesChanged: function(pointerValue)
                                            {
                                                if(ImageProcessingProvider.getTempChannels() !== 1)
                                                {
                                                    ArmanClass.notify("error", "تصویر خاکستری نمی باشد")
                                                    return;
                                                }

                                                ImageProcessingProvider.setBrightness(pointerValue)
                                            }
                                        }
                                    }
                                    MyButton{
                                        id: submitBrightnessBtn
                                        widthButton : Screen.width*0.05 //96
                                        heightButton: Screen.height*0.03888 //42
                                        fontPointSize : Screen.width*0.00625 //12
                                        textButton: "ثبت"
                                        anchors{
                                            verticalCenter: parent.verticalCenter
                                            left: parent.left
                                            leftMargin: Screen.width*0.00833 //16
                                        }
                                        onBtnClicked: function() {
                                            ImageProcessingProvider.addStep()
                                            sliderBrightness.pointerValue = 0
                                        }
                                    }
                                }

                                Rectangle{ //Divider
                                    width: parent.width - Screen.width*0.01666 //32
                                    height: 1 + Screen.height*0.000925 //1
                                    opacity: 0.3
                                    color: MyStyle.colorPrimaryLight
                                    anchors{
                                        right: parent.right
                                        rightMargin: Screen.width*0.00833 //16
                                    }
                                }

                                Column{
                                    width: parent.width

                                    Text {
                                        font.pointSize: Screen.width*0.00625 //12
                                        font.styleName: "Medium"
                                        text: "شارپنس :"
                                        color: MyStyle.colorText
                                        anchors{
                                            right: parent.right
                                            rightMargin: Screen.width*0.00833 //16
                                        }
                                    }

                                    Row{
                                        layoutDirection: Qt.RightToLeft
                                        height: Screen.height*0.05925 //64
                                        width: parent.width

                                        Row{
                                            anchors{
                                                verticalCenter: parent.verticalCenter
                                                right: parent.right
                                                rightMargin: Screen.width*0.00833 //16
                                            }
                                            spacing: Screen.width*0.00833 //16
                                            MyTextField{
                                                id: textfieldSharpness
                                                implicitWidth: Screen.width*0.0375 //72
                                                height: Screen.height*0.0333 //36
                                                validator: RegExpValidator { regExp: /[0-9]+/ }
                                                text: sliderSharpnessAmount.pointerValue
                                                anchors{
                                                    verticalCenter: parent.verticalCenter
                                                }
                                                onEditingFinished: {
                                                    if(sliderSharpnessAmount.from <= textfieldSharpness.text <= sliderSharpnessAmount.to){
                                                        sliderSharpnessAmount.pointerValue = textfieldSharpness.text
                                                    }
                                                    if (sliderSharpnessAmount.to < textfieldSharpness.text){
                                                        sliderSharpnessAmount.pointerValue = sliderSharpnessAmount.to
                                                    }
                                                    if(textfieldSharpness.text < sliderSharpnessAmount.from){
                                                        sliderSharpnessAmount.pointerValue = sliderSharpnessAmount.from
                                                    }
                                                }
                                            }
                                            MySlider{
                                                id: sliderSharpnessAmount
                                                from: 0
                                                to: 20
                                                step: 1
                                                pointerValue:0
                                                widthSlider: Screen.width*0.1041 //200
                                                height: Screen.height*0.0444 //48
                                                anchors{
                                                    verticalCenter: parent.verticalCenter
                                                }
                                                onValuesChanged: function(pointerValue)
                                                {
                                                    if(ImageProcessingProvider.getTempChannels() !== 1)
                                                    {
                                                        ArmanClass.notify("error", "تصویر خاکستری نمی باشد")
                                                        return;
                                                    }

                                                    ImageProcessingProvider.setSharpness(sliderSharpnessAmount.pointerValue, sliderSharpnessRadius.pointerValue)
                                                }
                                            }
                                        }

                                        MyButton{
                                            widthButton : Screen.width*0.05 //96
                                            heightButton: Screen.height*0.03888 //42
                                            fontPointSize : Screen.width*0.00625 //12
                                            textButton: "ثبت"
                                            anchors{
                                                verticalCenter: parent.verticalCenter
                                                left: parent.left
                                                leftMargin: Screen.width*0.00833 //16
                                            }
                                            onBtnClicked: function() {
                                                ImageProcessingProvider.addStep()
                                                sliderSharpnessAmount.pointerValue = 0
                                                sliderSharpnessRadius.pointerValue = 0
                                            }
                                        }
                                    }

                                    Row{
                                        layoutDirection: Qt.RightToLeft
                                        height: Screen.height*0.05925 //64
                                        width: parent.width

                                        Row{
                                            anchors{
                                                verticalCenter: parent.verticalCenter
                                                right: parent.right
                                                rightMargin: Screen.width*0.00833 //16
                                            }
                                            spacing: Screen.width*0.00833 //16
                                            MyTextField{
                                                id: textfieldSharpness1
                                                implicitWidth: Screen.width*0.0375 //72
                                                height: Screen.height*0.0333 //36
                                                validator: RegExpValidator { regExp: /[0-9]+/ }
                                                text: sliderSharpnessRadius.pointerValue
                                                anchors{
                                                    verticalCenter: parent.verticalCenter
                                                }
                                                onEditingFinished: {
                                                    if(sliderSharpnessRadius.from <= textfieldSharpness1.text <= sliderSharpnessRadius.to){
                                                        sliderSharpnessRadius.pointerValue = textfieldSharpness1.text
                                                    }
                                                    if (sliderSharpnessRadius.to < textfieldSharpness1.text){
                                                        sliderSharpnessRadius.pointerValue = sliderSharpnessRadius.to
                                                    }
                                                    if(textfieldSharpness1.text < sliderSharpnessRadius.from){
                                                        sliderSharpnessRadius.pointerValue = sliderSharpnessRadius.from
                                                    }
                                                }
                                            }
                                            MySlider{
                                                id: sliderSharpnessRadius
                                                from: 0
                                                to: 50
                                                pointerValue: 0
                                                widthSlider: Screen.width*0.1041 //200
                                                width: Screen.width*0.1041 //200
                                                height: Screen.height*0.0444 //48
                                                step : 1
                                                anchors{
                                                    verticalCenter: parent.verticalCenter
                                                }
                                                onValuesChanged: function(pointerValue)
                                                {
                                                    if(ImageProcessingProvider.getTempChannels() !== 1)
                                                    {
                                                        ArmanClass.notify("error", "تصویر خاکستری نمی باشد")
                                                        return;
                                                    }

                                                    ImageProcessingProvider.setSharpness(sliderSharpnessAmount.pointerValue, sliderSharpnessRadius.pointerValue)
                                                }
                                            }
                                        }
                                        MyButton{
                                            widthButton : Screen.width*0.05 //96
                                            heightButton: Screen.height*0.03888 //42
                                            fontPointSize : Screen.width*0.00625 //12
                                            textButton: "ثبت"
                                            anchors{
                                                verticalCenter: parent.verticalCenter
                                                left: parent.left
                                                leftMargin: Screen.width*0.00833 //16
                                            }
                                            onBtnClicked: function() {
                                                ImageProcessingProvider.addStep()
                                                sliderSharpnessAmount.pointerValue = 0
                                                sliderSharpnessRadius.pointerValue = 0
                                            }
                                        }
                                    }
                                }
                            }

                            Column{
                                id: levelBox
                                spacing: Screen.height*0.0074 //8
                                visible: false
                                width: parent.width
                                padding: Screen.height*0.01481 //16
                                anchors.right: parent.right

                                Rectangle{
                                    id: bgChart
                                    width: parent.width - Screen.width*0.01666 //32
                                    height: (parent.width - Screen.width*0.01666 /*32*/)/2.5
                                    color: "gray"
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    Image {
                                        property int currentFrameNumber;
                                        id: histoImage
                                        width: parent.width ; height: parent.height
                                        source: "image://ImageProcessingProvider/histo/" + histoImage.currentFrameNumber
                                        anchors.centerIn: parent


                                        Connections {
                                            target: ImageProcessingProvider
                                            onSignalUpdateImage: {
                                                histoImage.currentFrameNumber += 1
                                            }

                                            onSignalProcessImage: function() {
                                                histoImage.currentFrameNumber += 1
                                                histoImage.source = "image://ImageProcessingProvider/temp-histo/" + histoImage.currentFrameNumber

                                            }

                                            onSignalUpdateStep: function() {
                                                histoImage.currentFrameNumber += 1
                                                histoImage.source = "image://ImageProcessingProvider/histo/" + histoImage.currentFrameNumber

                                            }
                                        }
                                        fillMode: Image.Stretch
                                    }
                                }

                                Row{
                                    width: parent.width - Screen.width*0.01666 //32
                                    height: Screen.height*0.0444 //48
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    LevelRangebar {
                                        id : rangeValueGamma
                                        width: parent.width
                                        anchors{
                                            verticalCenter: parent.verticalCenter
                                        }
                                        from: 1
                                        to: /*(bitDepth == 16) ? 65535 : */255
                                        onValuesChanged: function(valueLowerLimit, pointerValue , valueUpperLimit) {
                                            if(ImageProcessingProvider.getTempChannels() !== 1)
                                            {
                                                ArmanClass.notify("error", "تصویر خاکستری نمی باشد")
                                                return;
                                            }

                                            ImageProcessingProvider.setLevel(valueLowerLimit, pointerValue, valueUpperLimit,bitDepth)
                                        }
                                    }
                                }

                                Row{
                                    width: parent.width- Screen.width*0.01666 //32
                                    height: Screen.height*0.0333 //36
                                    spacing: ((parent.width- Screen.width*0.01666 /*32*/)-Screen.width*0.15 /* 96*3 */)/2
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    MyTextField{
                                        id: textfieldValueLowerLimit
                                        validator: RegExpValidator { regExp: /[0-9]+/ }
                                        text: rangeValueGamma.valueLowerLimit
                                        width: Screen.width*0.05 //96
                                        height: Screen.height*0.0333 //36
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
                                        validator: RegExpValidator { regExp: /[0-9]+/ }
                                        text: rangeValueGamma.valueGama
                                        width: Screen.width*0.05 //96
                                        height: Screen.height*0.0333 //36
                                        onEditingFinished: {

                                            if (textfieldValueGamma.text < 0){
                                                rangeValueGamma.pointerValue = rangeValueGamma.valueUpperLimit
                                                rangeValueGamma.valueGama = 0
                                            }

                                            if(0 <= textfieldValueGamma.text <= 10){
                                                rangeValueGamma.valueGama = textfieldValueGamma.text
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
                                        validator: RegExpValidator { regExp: /[0-9]+/ }
                                        text: rangeValueGamma.valueUpperLimit
                                        width: Screen.width*0.05 //96
                                        height: Screen.height*0.0333 //36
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

                                Row{
                                    width: parent.width- Screen.width*0.01666 //32
                                    height: Screen.height*0.0444 //48
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    topPadding: Screen.height*0.0074 //8
                                    MyButton{
                                        widthButton : parent.width
                                        heightButton: Screen.height*0.0444 //48
                                        fontPointSize : Screen.width*0.00729 //14
                                        textButton: "ثبت"

                                        onBtnClicked: function() {
                                            ImageProcessingProvider.addStep()

                                            //valueGama
                                            rangeValueGamma.valueLowerLimit = 1
                                            rangeValueGamma.pointerValue = 128//(bitDepth == 16) ?  32768 : 128
                                            rangeValueGamma.valueGama = 1.0
                                            rangeValueGamma.valueUpperLimit = 255//(bitDepth == 16) ? 65535 : 255
                                        }
                                    }
                                }
                            }

                            Column{
                                visible: false
                                id:colorMapBox
                                spacing: Screen.height*0.0074 //8
                                padding: Screen.height*0.01481 //16
                                width: parent.width
                                anchors.right: parent.right
                                anchors.rightMargin: Screen.width*0.00833 //16

                                Text {
                                    font.pointSize: Screen.width*0.00625 //12
                                    text: "روش موردنظر را انتخاب کنید"
                                    color: MyStyle.colorText
                                    anchors.right: parent.right
                                }

                                Row{
                                    width: parent.width
                                    height: Screen.height*0.0444 //48
                                    spacing: Screen.width*0.00833 //16
                                    layoutDirection: Qt.RightToLeft
                                    anchors{
                                        right: parent.right
                                    }
                                    MyComboBoxImage{
                                        id : cBox4
                                        implicitHeight: Screen.height*0.0444 //48
                                        implicitWidth: parent.width - Screen.width*0.08333 //160
                                        textRole: "textLabel"
                                        valueRole: "key"
                                        onCurrentIndexChanged: {
                                            let k = parseInt(cBox4.currentIndex)

                                            if(k !== 0)
                                            {
                                                ImageProcessingProvider.setColormap(k)
                                            }
                                        }

                                        model :
                                            ListModel {
                                            id: cbItems
                                            ListElement { index:0;  textLabel: "لطفا انتخاب کنید";}
                                            ListElement { index:1;  textLabel: "پاییز";  imageSource: "qrc:/Images/colorMap/0_.bmp" }
                                            ListElement { index:2;  textLabel: "اسکلت";  imageSource: "qrc:/Images/colorMap/1_.bmp" }
                                            ListElement { index:3;  textLabel: "جت";  imageSource: "qrc:/Images/colorMap/2_.bmp" }
                                            ListElement { index:4;  textLabel: "زمستان";  imageSource: "qrc:/Images/colorMap/3_.bmp" }
                                            ListElement { index:5;  textLabel: "رنگین‌کمان";  imageSource: "qrc:/Images/colorMap/4_.bmp" }
                                            ListElement { index:6;  textLabel: "اقیانوس";  imageSource: "qrc:/Images/colorMap/5_.bmp" }
                                            ListElement { index:7;  textLabel: "تابستان";  imageSource: "qrc:/Images/colorMap/6_.bmp" }
                                            ListElement { index:8;  textLabel: "بهار";  imageSource: "qrc:/Images/colorMap/7_.bmp" }
                                            ListElement { index:9;  textLabel: "خنک";  imageSource: "qrc:/Images/colorMap/8_.bmp" }
                                            ListElement { index:10;  textLabel: "‌HSV";  imageSource: "qrc:/Images/colorMap/9_.bmp" }
                                            ListElement { index:11;  textLabel: "صورتی";  imageSource: "qrc:/Images/colorMap/10_.bmp" }
                                            ListElement { index:12;  textLabel: "داغ";  imageSource: "qrc:/Images/colorMap/11_.bmp" }
                                            ListElement { index:13;  textLabel: "ماگما";  imageSource: "qrc:/Images/colorMap/12_.bmp" }
                                            ListElement { index:14;  textLabel: "دوزخ";  imageSource: "qrc:/Images/colorMap/13_.bmp" }
                                            ListElement { index:15;  textLabel: "پلاسما";  imageSource: "qrc:/Images/colorMap/14_.bmp" }
                                            ListElement { index:16;  textLabel: "ویریدس";  imageSource: "qrc:/Images/colorMap/15_.bmp" }
                                            ListElement { index:17;  textLabel: "سیویدیس";  imageSource: "qrc:/Images/colorMap/16_.bmp" }
                                            ListElement { index:18;  textLabel: "گرگ‌ومیش";  imageSource: "qrc:/Images/colorMap/17_.bmp" }
                                            ListElement { index:19;  textLabel: "گرگ‌ومیش برعکس";  imageSource: "qrc:/Images/colorMap/18_.bmp" }
                                            ListElement { index:20;  textLabel: "توربو";  imageSource: "qrc:/Images/colorMap/19_.bmp" }
                                            ListElement { index:21;  textLabel: "سبزعمیق";  imageSource: "qrc:/Images/colorMap/20_.bmp" }
                                        }
                                    }
                                    MyButton{
                                        widthButton : Screen.width*0.05833 //112
                                        heightButton: Screen.height*0.0444 //48
                                        fontPointSize : Screen.width*0.00729 //14
                                        textButton: "ثبت"
                                        onBtnClicked: function() {
                                            let key = cBox4.currentIndex

                                            if(key === 0)
                                            {
                                                ArmanClass.notify("Warning", "لطفا یکی از موارد نقشه رنگی را وارد نمایید")
                                                return
                                            }

                                            ImageProcessingProvider.addStep()
                                            cBox4.currentIndex = 0

                                        }
                                    }
                                }
                            }

                            Column{
                                visible: false
                                id:labelBox
                                spacing: Screen.height*0.015
                                padding: Screen.width*0.0083 //16
                                width: parent.width
                                anchors.right: parent.right
                                anchors.rightMargin: Screen.width*0.00833 //16

                                Text {
                                    font.pointSize: Screen.width*0.00625 //12
                                    text: "اطلاعات مربوط به برچسب تصویر را وارد کنید:"
                                    color: MyStyle.colorText
                                    anchors.right: parent.right
                                }
                                Row{
                                    spacing: Screen.width*0.00415 //8
                                    padding: Screen.width*0.00833 //16
                                    width: parent.width
                                    height: Screen.height*0.02
                                    layoutDirection: Qt.RightToLeft

                                    Text {
                                        font.styleName: "Medium"
                                        font.pointSize: Screen.width*0.00625
                                        text: "برچسب"
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: MyStyle.colorText
                                    }

                                    MyTextField{
                                        id : labelText
                                        width:parent.width/6//3*parent.width/4 - Screen.height*0.0444 //48
                                        height : Screen.height*0.03
                                        anchors.verticalCenter: parent.verticalCenter
                                        text:  label
                                        focus: true
                                        Keys.onEnterPressed: save.btnClicked()
                                        Keys.onReturnPressed: save.btnClicked()
                                        Keys.onLeftPressed: nextButton.btnClicked()
                                        Keys.onRightPressed: previousButton.btnClicked()
                                        Keys.onDeletePressed: gridclear.clicked(Qt.LeftButton)
                                    }

                                    Text {
                                        visible: !isvisibleimage
                                        font.styleName: "Medium"
                                        font.pointSize: Screen.width*0.00625
                                        width: parent.width/5
                                        text: "تعداد قطعات"
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: MyStyle.colorText
                                    }

                                    MySpinBox{
                                        visible: !isvisibleimage
                                        id: numberOfParts
                                        editable : true
                                        anchors.verticalCenter: parent.verticalCenter
                                        inputValue: nofparts
                                        lowerlimit: 1
                                        upperlimit: 100
                                    }
                                }

                                Row{
                                    visible: !isvisibleimage
                                    spacing: Screen.width*0.00415 //8
                                    padding: Screen.width*0.00833 //16
                                    width: parent.width
                                    height: Screen.height*0.02
                                    layoutDirection: Qt.RightToLeft
                                    Text {
                                        font.styleName: "Medium"
                                        font.pointSize: Screen.width*0.00625
                                        width: parent.width/5
                                        text: "شروع سریال"
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: MyStyle.colorText
                                    }
                                    MyTextField{
                                        id : serialNoStart
                                        width:parent.width/4
                                        height : Screen.height*0.03
                                        anchors.verticalCenter: parent.verticalCenter
                                        text:  "1"
                                        maximumLength:10
                                        validator: RegExpValidator { regExp: /[0-9]+/ }
                                        onTextChanged: labelGrid.nextserial=text
                                        Keys.onEnterPressed: save.btnClicked()
                                        Keys.onReturnPressed: save.btnClicked()
                                        Keys.onLeftPressed: nextButton.btnClicked()
                                        Keys.onRightPressed:previousButton.btnClicked()
                                        Keys.onDeletePressed: gridclear.clicked(Qt.LeftButton)
                                    }
                                }

                                Row{
                                    visible: !isvisibleimage
                                    spacing: Screen.width*0.01
                                    padding: Screen.width*0.00833 //16
                                    width: parent.width
                                    height: Screen.height*0.03
                                    layoutDirection: Qt.RightToLeft
                                    Text {
                                        font.styleName: "Medium"
                                        font.pointSize: Screen.width*0.00625
                                        width: parent.width/18
                                        text: "سطر"
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: MyStyle.colorText
                                    }
                                    MySpinBox{
                                        id: numberOfRows
                                        anchors.verticalCenter: parent.verticalCenter
                                        inputValue: nofrows
                                        lowerlimit: 1
                                        upperlimit: Math.min(numberOfParts.inputValue,maxtablesize)
                                        onIncrease: labelGrid.redraw()
                                        onDecrease: labelGrid.redraw()
                                    }
                                    Text {
                                        font.styleName: "Medium"
                                        font.pointSize: Screen.width*0.00625
                                        width: parent.width/15
                                        text: "ستون"
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: MyStyle.colorText
                                    }
                                    MySpinBox{
                                        id: numberOfCols
                                        anchors.verticalCenter: parent.verticalCenter
                                        inputValue: nofcols
                                        lowerlimit: 1
                                        upperlimit: Math.min(numberOfParts.inputValue,maxtablesize)
                                        onIncrease: labelGrid.redraw()
                                        onDecrease: labelGrid.redraw()
                                    }
                                }

                                Component {
                                    id: myTextField;
                                    MyTextField {
                                        width:Screen.width*0.03;
                                        height:Screen.height*0.025;
                                        font.pointSize: Screen.width*0.004
                                        activeFocusOnTab: false
                                        MouseArea{
                                            anchors.fill: parent
                                            onClicked: {
                                                if(text==="")
                                                    if(labelGrid.fullcount<numberOfParts.inputValue){
                                                        text=labelText.text+labelGrid.nextserial
                                                        labelGrid.nextserial=incstring(labelGrid.nextserial,1)
                                                        labelGrid.fullcount++
                                                    }
                                                    else ArmanClass.notify("Error","همه قطعات برچسپ گذاری شده اند.")
                                                preview.text=text
                                            }
                                            onDoubleClicked: {
                                                text=""
                                                preview.text=text
                                                labelGrid.nextserial=incstring(labelGrid.nextserial,-1)
                                                labelGrid.fullcount--
                                            }
                                        }
                                    }
                                }

                                Row{
                                    visible: !isvisibleimage
                                    spacing: Screen.width*0.002
                                    padding: Screen.width*0.00833 //16
                                    width: parent.width
                                    height: Screen.height*0.04
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    Rectangle{
                                        color:MyStyle.colorBackground1
                                        border.color: MyStyle.colorPrimary
                                        border.width: 2
                                        height : parent.height
                                        width: parent.width/2
                                        anchors.horizontalCenter: parent.horizontalCenter
                                    TextEdit {
                                        id : preview
//                                        font.styleName: "Medium"
                                        font.pointSize: Screen.width*0.01
//                                        font.bold: true
//                                        height : parent.height*0.75
                                        color: MyStyle.colorText
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    }
                                }

                                Row{
                                    visible: !isvisibleimage
                                    spacing: Screen.width*0.002
                                    padding: Screen.width*0.004
                                    width: parent.width
                                    height: Screen.height*0.27
                                    MyIcon{
                                        sourceIcon: "qrc:/icons/error-circle.svg"
                                        colorIcon: MyStyle.colorPrimary
                                        sizeIcon: Screen.width*0.01
                                        MouseArea{
                                            id:gridclear
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                labelGrid.nextserial=serialNoStart.text
                                                labelList=[]
                                                preview.text=""
                                                labelGrid.fullcount=0
                                                for(var i=0;i<labelGrid.children.length;i++)
                                                    labelGrid.children[i].text=""
                                            }
                                        }
                                    }

                                    Grid {
                                        id:labelGrid
                                        property string nextserial:""
                                        property int fullcount
                                        rows: numberOfRows.inputValue
                                        columns: numberOfCols.inputValue
                                        spacing: 2

                                        function redraw(){
                                            var newcount=rows*columns
                                            var oldcount=children.length
                                            children=[]
                                            for( var i=0;i<newcount; i++)
                                                myTextField.createObject(labelGrid)

                                        }


                                        function initgrid(){
                                            var record,row,col,newserial,index
                                            var gridcol=parseInt(labelGrid.columns)
                                            fullcount=labelList.length
                                            if(fullcount===0 && lastlabelList && isvisibleimage===0){
                                                save.textButton="ثبت*"
                                                var count=lastlabelList.length/3;
                                                for(var i=0;i<count;i++){
                                                    row=lastlabelList[3*i]
                                                    col=lastlabelList[3*i+1]
                                                    newserial=incstring(lastlabelList[3*i+2],count)
                                                    if(newserial>nextserial) {
                                                        nextserial=incstring(newserial,1)
                                                        serialNoStart.text=nextserial
                                                    }
                                                    index=row*gridcol+col
                                                    labelGrid.children[index].text=labelText.text+newserial
                                                }
                                            }
                                            else{
                                                save.textButton="ثبت"
                                                for(var l in labelList){
                                                    let data=JSON.parse(labelList[l]);
                                                    row=parseInt(data.Row)
                                                    col=parseInt(data.Col)
                                                    newserial=data.Serial
                                                    if(parseInt(newserial)>parseInt(nextserial)) {
                                                        nextserial=incstring(newserial,1)
                                                        serialNoStart.text=nextserial
                                                    }
                                                    index=row*gridcol+col
                                                    labelGrid.children[index].text=labelText.text+newserial
                                                }
                                            }
                                        }
                                    }
                                }

                                    MyButton{
                                        id:save
                                        widthButton : parent.width/4
                                        heightButton: Screen.height*0.0444 //48
                                        fontPointSize : Screen.width*0.00729 //14
                                        textButton: "ثبت"
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        onBtnClicked: function savelabels() {
                                            var serialtable=[]
                                            var n=labelGrid.children.length
                                            var j=0
                                            for(var i=0;i<n;i++)
                                                if(labelGrid.children[i].text!=="") {
                                                    serialtable.push(Math.floor(i/labelGrid.columns))
                                                    serialtable.push(i%labelGrid.columns)
                                                    if (labelText.text) serialtable.push(labelGrid.children[i].text.split(labelText.text)[1])
                                                    else serialtable.push(labelGrid.children[i].text)
                                                }
                                            let errorcode=DatabaseHandler.updateProjectImageLabelByFilename(filename,labelText.text,numberOfParts.inputValue,
                                                                                                            numberOfRows.inputValue,numberOfCols.inputValue,serialtable)
                                            if(errorcode) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۲)")
                                            updateListImageGallery()
                                            lastlabel=labelText.text
                                            lastnofcols=numberOfCols.inputValue
                                            lastnofrows=numberOfRows.inputValue
                                            lastnofparts=numberOfParts.inputValue
                                            lastlabelList=serialtable
                                            ArmanClass.notify("Info","تغییرات ذخیره گردید.")
                                            textButton="ثبت"
                                        }
                                    }
                            }
                            Column{
                                visible: false
                                id: advanceBox
                                spacing: Screen.width*0.00415 //8
                                padding: Screen.width*0.00833 //16
                                width: parent.width
                                anchors.right: parent.right
                                anchors.rightMargin: Screen.width*0.00833 //16

                                Text {
                                    id : advanceText
                                    font.pointSize: Screen.width*0.00625 //12
                                    text: "در صورت نیاز به متد های پردازش تصویر بیشتر , میتوان از \nنرم افزار showFoto استفاده کرد ."
                                    color: MyStyle.colorText
                                    anchors.right: parent.right
                                }
                                Row{
                                    spacing: Screen.width*0.00415 //8
                                    padding: Screen.width*0.00833 //16
                                    width: parent.width
                                    MyButton{
                                        widthButton : parent.width - 2 * Screen.width*0.00729 //28
                                        heightButton: Screen.height*0.0444 //48
                                        fontPointSize : Screen.width*0.00729 //14
                                        textButton: "showFoto"
                                        onBtnClicked: function() {
                                            ImageProcessingProvider.showFoto(projectId)
                                        }
                                    }
                                }
                            }

                        }
                    }

                    Column{
                        width: parent.width
                        anchors.bottom: parent.bottom
                        spacing: Screen.height*0.0005
                        //                        padding: Screen.height*0.0001
                        anchors.right: parent.right

                        Rectangle{ //Divider
                            width: parent.width-Screen.width*0.01666 //32
                            height: 1 + Screen.height*0.000925 //1
                            opacity: 0.3
                            color: MyStyle.colorPrimaryLight
                            anchors{
                                right: parent.right
                                rightMargin: Screen.width*0.004166 //8
                            }
                        }

                        Row{
                            id : shoeEdgeImage
                            height: switchShoeEdgeImage.height
                            width: parent.width
                            layoutDirection: Qt.RightToLeft
                            spacing: width*0.72
                            Text {
                                text: "نمایش لبه تصویر"
                                color: MyStyle.colorText
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Switch {
                                id: switchShoeEdgeImage
                                anchors.verticalCenter: parent.verticalCenter
                                onClicked: {
                                    if(ImageProcessingProvider.getTempChannels() !== 1)
                                    {
                                        ArmanClass.notify("error", "تصویر خاکستری نمی باشد")
                                        return;
                                    }
                                    ImageProcessingProvider.setShowEdge(checked)
                                }
                            }
                        }
                        Row{
                            id : invertImage
                            height: switchinvertImage.height
                            width: parent.width
                            layoutDirection: Qt.RightToLeft
                            spacing: width*0.76
                            Text {
                                text: "اینورت تصویر"
                                color: MyStyle.colorText
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Switch {
                                id: switchinvertImage
                                onClicked: {
                                    if(ImageProcessingProvider.getTempChannels() !== 1)
                                    {
                                        ArmanClass.notify("error", "تصویر خاکستری نمی باشد")
                                        return;
                                    }
                                    ImageProcessingProvider.invert(checked)
                                }
                            }
                        }
                    }
                }
            }

            Rectangle{ //Divider
                width: parent.width; height: 1 + Screen.height*0.000925 //1
                opacity: 0.3
                color: MyStyle.colorPrimaryLight
            }

            Row{
                layoutDirection: Qt.RightToLeft
                width: parent.width
                height: Screen.height*0.0444 //48
                Row{
                    layoutDirection: Qt.RightToLeft
                    width: parent.width/2
                    height: Screen.height*0.0444 //48
                    spacing: Screen.width*0.004166 //8
                    rightPadding: Screen.width*0.004166 //8
                    MyButton{
                        textButton: "ثبت و ذخیره"
                        widthButton: Screen.width*0.07291 //140
                        heightButton: Screen.height*0.0444 //48
                        bgColorButton : MyStyle.colorPrimary
                        fontPointSize: Screen.width*0.00729 //14
                        anchors.verticalCenter: parent.verticalCenter
                        onBtnClicked: {

                            //insert imageViewerSelected component shapeList to image before save
                            for (var i = 0; i < imageViewerSelected.shapeList.length; i++){
                                let currentObj= imageViewerSelected.shapeList[i]
                                if(currentObj.type === "text"){
                                    ImageProcessingProvider.addText(currentObj.text, currentObj.x, currentObj.y, currentObj.font.pointSize, currentObj.color);
                                    ImageProcessingProvider.addStep()
                                    continue
                                }
                                if(currentObj.type === "line"){
                                    ImageProcessingProvider.addLine(currentObj.startx, currentObj.starty, currentObj.endx, currentObj.endy)
                                    ImageProcessingProvider.addStep()
                                    continue
                                }
                                if(currentObj.type === "rect"){
                                    ImageProcessingProvider.addRectangle(currentObj.x, currentObj.y, currentObj.width, currentObj.height)
                                    ImageProcessingProvider.addStep()
                                    continue
                                }
                                if(currentObj.type === "circle"){
                                    ImageProcessingProvider.addCircle(currentObj.x, currentObj.y, currentObj.width, currentObj.height)
                                    ImageProcessingProvider.addStep()
                                    continue
                                }
                            }
                            //destroy all shape
                            for (var j = 0; j < imageViewerSelected.shapeList.length; j++)
                                imageViewerSelected.shapeList[j].destroy();
                            imageViewerSelected.shapeList = [];

                            // save image
                            if(!ImageProcessingProvider.saveImage())
                            {
                                ArmanClass.notify("Error", "خطا در ذخیره تصویر ویرایش شده")
                                return
                            }

                            // update the database and set the image as the edited image
                            // ...

                            // emit signal to raise an event to components that we need to update
                            updateListImageGallery()
                            ArmanClass.notify("Success", "تصویر ویرایش شده با موفقیت ذخیره گردید ")
                        }
                    }

                    MyButton{
                        id:returnback
                        widthButton: Screen.width*0.07291 //140
                        heightButton: Screen.height*0.0444 //48
                        textButton: "بازگشت"
                        colorTextButton: MyStyle.colorErorr
                        fontPointSize:  Screen.width*0.00729 //14
                        bgColorButton: "transparent"
                        borderColorButton: MyStyle.colorErorr
                        widthBorderButton: Screen.width*0.00104 //2
                        hoverColorBorderButton : MyStyle.colorErorrLight
                        hoverColorTextButton: MyStyle.colorErorrLight
                        hoverColorBgButton: "transparent"
                        anchors.verticalCenter: parent.verticalCenter
                        onBtnClicked: {
                            for (var i = 0; i < imageViewerSelected.shapeList.length; i++)
                                imageViewerSelected.shapeList[i].destroy();
                            imageViewerSelected.shapeList = [];
                            popupSelectImage.close()
                        }
                    }
                }
                Row{
                    width: parent.width/2
                    layoutDirection: Qt.LeftToRight
                    spacing: 8
                    MyButton{
                        id:nextButton
                        textButton: "قبلی  "
                        direction: "LTR"
                        widthButton: Screen.width*0.06041 //116
                        heightButton: Screen.height*0.0444 //48
                        spacingTextIcon: 0
                        sourceIcon: "qrc:/icons/left.svg"
                        hoverColorTextButton: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                        fontPointSize: Screen.width*0.00729 //14
                        onBtnClicked: {
                            for (var i = 0; i < imageViewerSelected.shapeList.length; i++)
                                imageViewerSelected.shapeList[i].destroy();
                            imageViewerSelected.shapeList = [];
                            nextimage()
                        }
                    }
                    MyButton{
                        id:previousButton
                        textButton: "  بعدی"
                        widthButton: Screen.width*0.06041 //116
                        heightButton: Screen.height*0.0444 //48
                        spacingTextIcon: 0
                        sourceIcon: "qrc:/icons/right.svg"
                        hoverColorTextButton: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                        fontPointSize: Screen.width*0.00729 //14
                        onBtnClicked: {
                            for (var i = 0; i < imageViewerSelected.shapeList.length; i++)
                                imageViewerSelected.shapeList[i].destroy();
                            imageViewerSelected.shapeList = [];
                            previousimage()
                        }
                    }

                }
            }
        }
    }
}
