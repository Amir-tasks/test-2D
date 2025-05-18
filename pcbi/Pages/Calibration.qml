import QtQuick 2.9
import QtGraphicalEffects 1.15
import QtQuick.Controls 2.5
import QtQuick.Window 2.3
import QtQuick.Shapes 1.15
import "qrc:/"
import "qrc:/Component/Base"
import "qrc:/Component/Combination"

Item {
    id: item
    signal btnBackClicked()
    signal cameratypechanged()
    signal cropregionupdated()
    signal buttonVisibleClicked()
    signal buttonInVisibleClicked()
    signal buttonVisibleTableClicked()
    signal buttonVisibleTableDistoredClicked()
    signal buttonLocationCalibrationClicked()

    property int x1: Screen.width*0.02604 //50
    property int y1: Screen.height*0.04629 //50
    property int x2: bgPerspective.width - Screen.width*0.02604 //50
    property int y2: Screen.height*0.04629 //50
    property int x3: bgPerspective.width - Screen.width*0.02604 //50
    property int y3: bgPerspective.height - Screen.height*0.04629 //50
    property int x4: Screen.width*0.02604 //50
    property int y4: bgPerspective.height - Screen.height*0.04629 //50

    property int xVisible1: Screen.width*0.02604 //50
    property int yVisible1: Screen.height*0.04629 //50
    property int xVisible2: bgPerspective.width - Screen.width*0.02604 //50
    property int yVisible2: Screen.height*0.04629 //50
    property int xVisible3: bgPerspective.width - Screen.width*0.02604 //50
    property int yVisible3: bgPerspective.height - Screen.height*0.04629 //50
    property int xVisible4: Screen.width*0.02604 //50
    property int yVisible4: bgPerspective.height - Screen.height*0.04629 //50

    property bool prespectiveConfigMode: false
    property bool cropConfigMode: false
    property bool distortionConfigMode: false
    property int cameratypevalue:1

    property double scaleWidth: RealtimeImageProvider.getScaleWidth()
    property double scaleHeight: RealtimeImageProvider.getScaleHeight()

    property var distortioncoefdata1: getDistortioncoefCalibration(1)
    property var distortioncoefdata2: getDistortioncoefCalibration(2)
    property var distortioncoef:[0,JSON.parse(distortioncoefdata1),JSON.parse(distortioncoefdata2)]

    property var distortioncoefvisibledata1: DatabaseHandler.getDistortioncoefVisibleCalibration(1)
    property var distortioncoefvisibledata2: DatabaseHandler.getDistortioncoefVisibleCalibration(2)
    property var distortioncoefvisible:[0,JSON.parse(distortioncoefvisibledata1),JSON.parse(distortioncoefvisibledata2)]

    property var sphericalmatdata1: getSphericalmatCalibration(1)
    property var sphericalmatdata2: getSphericalmatCalibration(2)
    property var sphericalmat:[0,JSON.parse(sphericalmatdata1),JSON.parse(sphericalmatdata2)]

    property var sphericalmatvisibledata1: DatabaseHandler.getSphericalmatVisibleCalibration(1)
    property var sphericalmatvisibledata2: DatabaseHandler.getSphericalmatVisibleCalibration(2)
    property var sphericalmatvisible:[0,JSON.parse(sphericalmatvisibledata1),JSON.parse(sphericalmatvisibledata2)]

    property var cropregiondata1: getCropregionCalibration(1)
    property var cropregiondata2: getCropregionCalibration(2)
    property var cropregion:[0,JSON.parse(cropregiondata1),JSON.parse(cropregiondata2)]

    property var cropregionvisibledata1: DatabaseHandler.getCropregionVisibleCalibration(1)
    property var cropregionvisibledata2: DatabaseHandler.getCropregionVisibleCalibration(2)
    property var cropregionvisible:[0,JSON.parse(cropregionvisibledata1),JSON.parse(cropregionvisibledata2)]

    property int xStart: cropregion[cameratypevalue].TopLeftX/scaleWidth
    property int yStart: cropregion[cameratypevalue].TopLeftY/scaleWidth
    property int xEnd: cropregion[cameratypevalue].BottomRightX/scaleWidth
    property int yEnd: cropregion[cameratypevalue].BottomRightY/scaleWidth

    property int xStartVisible: cropregionvisible[cameratypevalue].TopLeftX/scaleWidth
    property int yStartVisible: cropregionvisible[cameratypevalue].TopLeftY/scaleWidth
    property int xEndVisible: cropregionvisible[cameratypevalue].BottomRightX/scaleWidth
    property int yEndVisible: cropregionvisible[cameratypevalue].BottomRightY/scaleWidth

    property int cropregion_xStart: cropregion[cameratypevalue].TopLeftX
    property int cropregion_yStart: cropregion[cameratypevalue].TopLeftY
    property int cropregion_xEnd: cropregion[cameratypevalue].BottomRightX
    property int cropregion_yEnd: cropregion[cameratypevalue].BottomRightY

    property int cropregion_xStartVisible: cropregionvisible[cameratypevalue].TopLeftX
    property int cropregion_yStartVisible: cropregionvisible[cameratypevalue].TopLeftY
    property int cropregion_xEndVisible: cropregionvisible[cameratypevalue].BottomRightX
    property int cropregion_yEndVisible: cropregionvisible[cameratypevalue].BottomRightY

    property var perspectivedata1: getPerspectiveCalibration(1)
    property var perspectivedata2: getPerspectiveCalibration(2)
    property var perspective:[0,JSON.parse(perspectivedata1),JSON.parse(perspectivedata2)]

    property var perspectivevisibledata1: getPerspectiveVisibleCalibration(1)
    property var perspectivevisibledata2: getPerspectiveVisibleCalibration(2)
    property var perspectivevisible:[0,JSON.parse(perspectivevisibledata1),JSON.parse(perspectivevisibledata2)]

    property var rotationflipdata1: getRotationflipCalibration(1)
    property var rotationflipdata2: getRotationflipCalibration(2)
    property var rotationflip:[0,JSON.parse(rotationflipdata1),JSON.parse(rotationflipdata2)]

    property var rotationflipvisibledata1: getRotationflipVisibleCalibration(1)
    property var rotationflipvisibledata2: getRotationflipVisibleCalibration(2)
    property var rotationflipvisible:[0,JSON.parse(rotationflipvisibledata1),JSON.parse(rotationflipvisibledata2)]

    property int rotate: -1
    property bool fliph: false
    property bool flipv: false

    property bool showVisibleCamera: false
    property bool showVisibleTableCamera: false
    property bool showinVisibleCamera: false
    property bool showVisibleTableDistoredCamera: false

    property int rotatevisible: -1
    property bool fliphvisible: false
    property bool flipvvisible: false

    property string projectName: (ArmanClass.getPname() === "") ? "P103" : ArmanClass.getPname()

    function getPerspectiveCalibration(cameratype){
        let result=DatabaseHandler.getPerspectiveCalibration(cameratype)
        if(result===-1){
            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۹)")
            return null
        }
        return result
    }

    function getSphericalmatCalibration(cameratype){
        let result=DatabaseHandler.getSphericalmatCalibration(cameratype)
        if(result===-1){
            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۴۰)")
            return null
        }
        return result
    }

    function getPerspectiveVisibleCalibration(cameratype){
        let result=DatabaseHandler.getPerspectiveVisibleCalibration(cameratype)
        if(result===-1){
            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۴۱)")
            return null
        }
        return result
    }

    function getCropregionCalibration(cameratype){
        let result=DatabaseHandler.getCropregionCalibration(cameratype)
        if(result===-1){
            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۴۲)")
            return null
        }
        return result
    }

    function getRotationflipCalibration(cameratype){
        let result=DatabaseHandler.getRotationflipCalibration(cameratype)
        if(result===-1){
            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۴۳)")
            return null
        }
        return result
    }

    function getRotationflipVisibleCalibration(cameratype){
        let result=DatabaseHandler.getRotationflipVisibleCalibration(cameratype)
        if(result===-1){
            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۴۵)")
            return null
        }
        return result
    }

    function getDistortioncoefCalibration(cameratype){
        let result=DatabaseHandler.getDistortioncoefCalibration(cameratype)
        if(result===-1){
            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۴۴)")
            return null
        }
        return result
    }


    Component.onCompleted: {
        showVisibleCamera = false
        showinVisibleCamera = true
        showVisibleTableCamera = false
        showVisibleTableDistoredCamera = false

        CCUHandler.homing()
    }

    onCameratypechanged : function (newcameratype) {
        cameratypevalue = newcameratype
    }

    onButtonVisibleClicked : function () {
        showVisibleCamera = true
        showinVisibleCamera = false
        showVisibleTableCamera = false
        showVisibleTableDistoredCamera = false
    }

    onButtonVisibleTableClicked : function () {
        showVisibleCamera = false
        showinVisibleCamera = false
        showVisibleTableCamera = true
        showVisibleTableDistoredCamera = false
    }


    onButtonInVisibleClicked : function () {
        showVisibleCamera = false
        showinVisibleCamera = true
        showVisibleTableCamera = false
        showVisibleTableDistoredCamera = false
    }

    onButtonVisibleTableDistoredClicked : function () {
        showVisibleCamera = false
        showinVisibleCamera = false
        showVisibleTableCamera = false
        showVisibleTableDistoredCamera = true
    }


    onCropregionupdated : function () {
        if (!showVisibleTableCamera){
            cropregion_xStart = cropregion[cameratypevalue].TopLeftX
            cropregion_yStart = cropregion[cameratypevalue].TopLeftY
            cropregion_xEnd   = cropregion[cameratypevalue].BottomRightX
            cropregion_yEnd   = cropregion[cameratypevalue].BottomRightY
        } else {
            cropregion_xStartVisible = cropregionvisible[cameratypevalue].TopLeftX
            cropregion_yStartVisible = cropregionvisible[cameratypevalue].TopLeftY
            cropregion_xEndVisible   = cropregionvisible[cameratypevalue].BottomRightX
            cropregion_yEndVisible   = cropregionvisible[cameratypevalue].BottomRightY
        }
    }


    function update_scales () {
        scaleWidth =  RealtimeImageProvider.getScaleWidth()
        scaleHeight = RealtimeImageProvider.getScaleHeight()
        console.log(" update_scales :"+scaleWidth+" "+scaleHeight)

    }
    function update_calibration_config_mode(distortion_config_enable, crop_config_enable, perspective_config_enable)
    {
        RealtimeImageProvider.setCalibrationMode(true)
        cropConfigMode = crop_config_enable
        prespectiveConfigMode = perspective_config_enable
        distortionConfigMode = distortion_config_enable

    }

    function update_realtimeprovider_acting_mode(distortion_enable, crop_enable, perspective_enable)
    {
        RealtimeImageProvider.enableDistortion(distortion_enable)
        RealtimeImageProvider.enableCrop(crop_enable)
        RealtimeImageProvider.enablePespective(perspective_enable)
        update_scales()

    }

    function update_crop_region()
    {
        if (!showVisibleTableCamera){
            console.log(" scaleWidth scaleHeight :"+scaleWidth+" "+scaleHeight)
            console.log(" item.xStart  item.yStart :"+item.xStart+" "+item.yStart)
            var topleftx = item.cropregion[item.cameratypevalue].TopLeftX = item.xStart * scaleWidth
            var toplefty = item.cropregion[item.cameratypevalue].TopLeftY = item.yStart * scaleHeight
            var bottomrightx = item.cropregion[item.cameratypevalue].BottomRightX = item.xEnd * scaleWidth
            var bottomrighty = item.cropregion[item.cameratypevalue].BottomRightY = item.yEnd * scaleHeight

            console.log(" crop region data :"+topleftx+" "+toplefty+" "+bottomrightx+" "+bottomrighty)

            RealtimeImageProvider.setCrop(topleftx,toplefty,bottomrightx,bottomrighty)
            item.update_scales()
            cropregionupdated()
        } else {
            topleftx = item.cropregionvisible[item.cameratypevalue].TopLeftX = item.xStartVisible * scaleWidth
            toplefty = item.cropregionvisible[item.cameratypevalue].TopLeftY = item.yStartVisible * scaleHeight
            bottomrightx = item.cropregionvisible[item.cameratypevalue].BottomRightX = item.xEndVisible * scaleWidth
            bottomrighty = item.cropregionvisible[item.cameratypevalue].BottomRightY = item.yEndVisible * scaleHeight

            console.log(" crop region data :"+topleftx+" "+toplefty+" "+bottomrightx+" "+bottomrighty)

            item.update_scales()
            cropregionupdated()
        }

    }

    Column{
        width: parent.width
        height: parent.height
        spacing: Screen.height*0.0074 //8
        anchors.horizontalCenter: parent.horizontalCenter
        topPadding: Screen.height*0.0074 //8
        leftPadding: Screen.width*0.00833 //16
        Rectangle{
            width: parent.width
            height: Screen.height*0.05925 //64
            color: "transparent"
            Rectangle{
                height: parent.height
                width: parent.width
                color: "transparent"
                anchors.right: parent.right
                Row{
                    anchors.fill: parent
                    layoutDirection: Qt.RightToLeft
                    spacing: Screen.width*0.00625 //12
                    MyButton{
                        widthButton: parent.height - Screen.height*0.01481 //16
                        heightButton: parent.height - Screen.height*0.01481 //16
                        anchors.verticalCenter: parent.verticalCenter
                        sourceIcon: "qrc:/icons/back.svg"
                        onBtnClicked: {
                            btnBackClicked()
                            RealtimeImageProvider.setCalibrationMode(false)

                            update_realtimeprovider_acting_mode(false, false, false)

                            RealtimeImageProvider.stopCamera()
                            GCUHandler.stop()
                            CCUHandler.setRGB(false)
                        }
                    }
                    Text{
                        text: "کالیبریشین "
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                        font.pointSize: Screen.width*0.00833 //16
                        font.styleName: "Medium"
                    }
                }
            }
        }
        Rectangle{//Divider
            width: parent.width
            height: Screen.height*0.000925 + 1 //1
            color: MyStyle.colorPrimary
        }
        Row{
            width: parent.width
            height: parent.height
            spacing: Screen.width*0.004166 //8

            Column{
                width: parent.width*3/4 - Screen.width*0.004166 //8
                height: parent.height - Screen.height*0.0888 //64-(8*4)
                spacing: Screen.height*0.0074 //8
                Rectangle{
                    width: parent.width
                    height: (parent.height)
                    color: MyStyle.colorBackground
                    radius: Screen.width*0.00625 //12
                    Image{
                        property int inVisibleCurrentFrameNumber: 0 ;
                        property int visibleCurrentFrameNumber: 0;
                        property int visibleTableCurrentFrameNumber: 0;
                        property int visibleUnDistoredFrameNumber: 0;

                        id: bgPerspective
                        width: Screen.width*0.46875 //900
                        height: Screen.width*0.46875 //900
                        anchors.centerIn: parent
                        source: (showinVisibleCamera === true) ? "image://RealtimeImageProvider/image/" + bgPerspective.inVisibleCurrentFrameNumber : ((showVisibleTableCamera === true) ?   "image://VisibleImageProvider/undistored/" + bgPerspective.visibleUnDistoredFrameNumber: ((showVisibleCamera === true) ? "image://VisibleImageProvider/image/" + bgPerspective.visibleCurrentFrameNumber : ((showVisibleTableDistoredCamera === true) ? "image://VisibleImageProvider/table/" + bgPerspective.visibleTableCurrentFrameNumber: "")))
                        Connections {
                            target: RealtimeImageProvider
                            function onSignalNewFrameReady() {
                                bgPerspective.inVisibleCurrentFrameNumber += 1
                            }
                        }
                        Connections {
                            target: VisibleImageProvider
                            onSignalNewFrameReady: {
                                bgPerspective.visibleCurrentFrameNumber += 1
                            }
                        }
                        Connections {
                            target: VisibleImageProvider
                            function onSignalNewTableReady() {
                                bgPerspective.visibleTableCurrentFrameNumber += 1
                            }
                        }
                        Connections {
                            target: VisibleImageProvider
                            function onsignalNewUndistoredFramReady() {
                                bgPerspective.visibleUnDistoredFrameNumber += 1
                            }
                        }

                        fillMode: Image.Stretch



                        //================= Prespective =======================
                        Shape {
                            visible: prespectiveConfigMode
                            ShapePath {
                                strokeWidth: Screen.width*0.00104 //2
                                strokeColor: "white"
                                fillColor: "transparent"
                                dashPattern: [ 1, 4 ]
                                startX: (showVisibleTableCamera) ? item.xVisible1 : item.x1
                                startY: (showVisibleTableCamera) ? item.yVisible1 : item.y1
                                PathLine {
                                    x: (showVisibleTableCamera) ? item.xVisible2 : item.x2
                                    y: (showVisibleTableCamera) ? item.yVisible2 : item.y2
                                }
                                PathLine {
                                    x: (showVisibleTableCamera) ? item.xVisible3 : item.x3
                                    y: (showVisibleTableCamera) ? item.yVisible3 : item.y3
                                }
                                PathLine {
                                    x: (showVisibleTableCamera) ? item.xVisible4 : item.x4
                                    y: (showVisibleTableCamera) ? item.yVisible4 : item.y4
                                }
                                PathLine {
                                    x: (showVisibleTableCamera) ? item.yVisible1 : item.x1
                                    y: (showVisibleTableCamera) ? item.yVisible1 : item.y1
                                }
                            }
                        }
                        Rectangle{
                            visible: prespectiveConfigMode
                            id: circle1
                            x: (showVisibleTableCamera) ? item.xVisible1-width/2 : item.x1-width/2
                            y: (showVisibleTableCamera) ? item.yVisible1-height/2 : item.y1-height/2
                            width: Screen.width*0.01041 //20
                            height: Screen.height*0.01851 //20
                            color: "#99FF0000"
                            radius: width/2
                            Rectangle{
                                width: parent.width
                                height: Screen.height*0.000925 + 1 //1
                                anchors.centerIn: parent
                            }
                            Rectangle{
                                width: Screen.width*0.00052 + 1 //1
                                height: parent.height
                                anchors.centerIn: parent
                            }
                            MouseArea{
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                drag.target: circle1
                                drag.minimumX: -0.5*circle1.width
                                drag.maximumX: (showVisibleTableCamera) ? item.xVisible2-1.5*circle1.width : item.x2-1.5*circle1.width
                                drag.minimumY:  -0.5*circle1.height
                                drag.maximumY: (showVisibleTableCamera) ? item.yVisible4-1.5*circle1.height : item.y4-1.5*circle1.height
                                onPositionChanged: {
                                    if (!showVisibleTableCamera){
                                        item.x1 = circle1.x+circle1.width/2
                                        item.y1 = circle1.y+circle1.height/2
                                    } else {
                                        item.xVisible1 = circle1.x+circle1.width/2
                                        item.yVisible1 = circle1.y+circle1.height/2
                                    }
                                }
                            }
                        }
                        Rectangle{
                            visible: prespectiveConfigMode
                            id: circle2
                            x: (showVisibleTableCamera) ? item.xVisible2-width/2 : item.x2-width/2
                            y: (showVisibleTableCamera) ? item.yVisible2-height/2 : item.y2-height/2
                            width: Screen.width*0.01041 //20
                            height: Screen.height*0.01851 //20
                            color: "#99FF0000"
                            radius: width/2
                            Rectangle{
                                width: parent.width
                                height: Screen.height*0.000925 + 1 //1
                                anchors.centerIn: parent
                            }
                            Rectangle{
                                width: Screen.width*0.00052 + 1 //1
                                height: parent.height
                                anchors.centerIn: parent
                            }
                            MouseArea{
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                drag.target: circle2
                                drag.minimumX: (showVisibleTableCamera) ? item.xVisible1+circle2.width/2 : item.x1+circle2.width/2
                                drag.maximumX: bgPerspective.width-circle2.width/2
                                drag.minimumY: -0.5*circle1.height
                                drag.maximumY: (showVisibleTableCamera) ? item.yVisible3-1.5*circle2.height : item.y3-1.5*circle2.height
                                onPositionChanged: {
                                    if (!showVisibleTableCamera) {
                                        item.x2 = circle2.x+circle2.width/2
                                        item.y2 = circle2.y+circle2.height/2
                                    } else {
                                        item.xVisible2 = circle2.x+circle2.width/2
                                        item.yVisible2 = circle2.y+circle2.height/2
                                    }
                                }
                            }
                        }
                        Rectangle{
                            visible: prespectiveConfigMode
                            id: circle3
                            x: (showVisibleTableCamera) ? item.xVisible3-width/2 : item.x3-width/2
                            y: (showVisibleTableCamera) ? item.yVisible3-height/2 : item.y3-height/2
                            width: Screen.width*0.01041 //20
                            height: Screen.height*0.01851 //20
                            color: "#99FF0000"
                            radius: width/2
                            Rectangle{
                                width: parent.width
                                height: Screen.height*0.000925 + 1 //1
                                anchors.centerIn: parent
                            }
                            Rectangle{
                                width: Screen.width*0.00052 + 1 //1
                                height: parent.height
                                anchors.centerIn: parent
                            }
                            MouseArea{
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                drag.target: circle3
                                drag.minimumX: (showVisibleTableCamera) ? item.xVisible4+circle3.width/2 : item.x4+circle3.width/2
                                drag.maximumX: bgPerspective.width-circle3.width/2
                                drag.minimumY: (showVisibleTableCamera) ? item.yVisible2+circle3.width/2 : item.y2+circle3.width/2
                                drag.maximumY: bgPerspective.height-circle3.height/2
                                onPositionChanged: {
                                    if (!showVisibleTableCamera) {
                                        item.x3 = circle3.x+circle3.width/2
                                        item.y3 = circle3.y+circle3.height/2
                                    } else {
                                        item.xVisible3 = circle3.x+circle3.width/2
                                        item.yVisible3 = circle3.y+circle3.height/2
                                    }
                                }
                            }
                        }
                        Rectangle{
                            visible: prespectiveConfigMode
                            id: circle4
                            x: (showVisibleTableCamera) ? item.xVisible4-width/2 : item.x4-width/2
                            y: (showVisibleTableCamera) ? item.yVisible4-height/2 :  item.y4-height/2
                            width: Screen.width*0.01041 //20
                            height: Screen.height*0.01851 //20
                            color: "#99FF0000"
                            radius: width/2
                            Rectangle{
                                width: parent.width
                                height: Screen.height*0.000925 + 1 //1
                                anchors.centerIn: parent
                            }
                            Rectangle{
                                width: Screen.width*0.00052 + 1 //1
                                height: parent.height
                                anchors.centerIn: parent
                            }
                            MouseArea{
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                drag.target: circle4
                                drag.minimumX: -0.5*circle1.width
                                drag.maximumX: (showVisibleTableCamera) ? item.xVisible3-1.5*circle4.width : item.x3-1.5*circle4.width
                                drag.minimumY: (showVisibleTableCamera) ? item.yVisible1+circle4.width/2 : item.y1+circle4.width/2
                                drag.maximumY: bgPerspective.height-circle4.height/2
                                onPositionChanged: {
                                    if(!showVisibleTableCamera){
                                        item.x4 = circle4.x+circle4.width/2
                                        item.y4 = circle4.y+circle4.height/2
                                    } else {
                                        item.xVisible4 = circle4.x+circle4.width/2
                                        item.yVisible4 = circle4.y+circle4.height/2
                                    }
                                }
                            }
                        }

                        //================= Crop =======================
                        Shape {
                            id: cropShape

                            visible: cropConfigMode
                            ShapePath {
                                strokeWidth: Screen.width*0.00104 //2
                                strokeColor: "white"
                                fillColor: "transparent"

                                dashPattern: [ 1, 4 ]
                                startX: (showVisibleTableCamera) ? item.xStartVisible : item.xStart
                                startY: (showVisibleTableCamera) ? item.yStartVisible : item.yStart
                                PathLine {
                                    x: (showVisibleTableCamera) ? item.xEndVisible :item.xEnd
                                    y: (showVisibleTableCamera) ? item.yStartVisible :item.yStart
                                }
                                PathLine {
                                    x: (showVisibleTableCamera) ? item.xEndVisible :item.xEnd
                                    y: (showVisibleTableCamera) ? item.yEndVisible :item.yEnd
                                }
                                PathLine {
                                    x: (showVisibleTableCamera) ? item.xStartVisible :item.xStart
                                    y: (showVisibleTableCamera) ? item.yEndVisible :item.yEnd
                                }
                                PathLine {
                                    x: (showVisibleTableCamera) ? item.xStartVisible :item.xStart
                                    y: (showVisibleTableCamera) ? item.yStartVisible :item.yStart
                                }
                            }
                        }
                        Rectangle{
                            visible: cropConfigMode
                            id: circleStart
                            x: (showVisibleTableCamera) ? item.xStartVisible-width/2 : item.xStart-width/2
                            y: (showVisibleTableCamera) ? item.yStartVisible-height/2 : item.yStart-height/2
                            width: Screen.width*0.01041 //20
                            height: Screen.height*0.01851 //20
                            color: "#99FF0000"
                            radius: width/2
                            Rectangle{
                                width: parent.width
                                height: Screen.height*0.000925 + 1 //1
                                anchors.centerIn: parent
                            }
                            Rectangle{
                                width: Screen.width*0.00052 + 1 //1
                                height: parent.height
                                anchors.centerIn: parent
                            }
                            MouseArea{
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                drag.target: circleStart
                                drag.minimumX: -0.5*circleStart.width
                                drag.maximumX: (showVisibleTableCamera) ? (item.xEndVisibled)-1.5*circleStart.width :(item.xEnd)-1.5*circleStart.width
                                drag.minimumY: -0.5*circleStart.height
                                drag.maximumY: (showVisibleTableCamera) ? item.yEndVisible-1.5*circleStart.height : item.yEnd-1.5*circleStart.height
                                onPositionChanged: {
                                    if (showVisibleTableCamera){
                                        item.xStartVisible = circleStart.x+circleStart.width/2
                                        item.yStartVisible = circleStart.y+circleStart.height/2
                                    } else {
                                        item.xStart = circleStart.x+circleStart.width/2
                                        item.yStart = circleStart.y+circleStart.height/2
                                    }
                                    item.update_crop_region()
                                    console.log("update_crop_region start done")

                                }
                            }
                        }
                        Rectangle{
                            visible: cropConfigMode
                            id: circleEnd
                            x: (showVisibleTableCamera) ? item.xEndVisible-width/2 : item.xEnd-width/2
                            y: (showVisibleTableCamera) ? item.yEndVisible-height/2 : item.yEnd-height/2
                            width: Screen.width*0.01041 //20
                            height: Screen.height*0.01851 //20
                            color: "#99FF0000"
                            radius: width/2
                            Rectangle{
                                width: parent.width
                                height: Screen.height*0.000925 + 1 //1
                                anchors.centerIn: parent
                            }
                            Rectangle{
                                width: Screen.width*0.00052 + 1 //1
                                height: parent.height
                                anchors.centerIn: parent
                            }
                            MouseArea{
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                drag.target: circleEnd
                                drag.minimumX: (showVisibleTableCamera) ? item.xStartVisible+circleEnd.width/2 :  item.xStart+circleEnd.width/2
                                drag.maximumX: bgPerspective.width-circleEnd.width/2
                                drag.minimumY: (showVisibleTableCamera) ? item.yStartVisible+circleEnd.width/2 : item.yStart+circleEnd.width/2
                                drag.maximumY: bgPerspective.height-circleEnd.height/2
                                onPositionChanged: {
                                    if (showVisibleTableCamera){
                                        item.xEndVisible = (circleEnd.x+circleEnd.width/2)
                                        item.yEndVisible = (circleEnd.y+circleEnd.height/2)
                                    } else {
                                        item.xEnd = (circleEnd.x+circleEnd.width/2)
                                        item.yEnd = (circleEnd.y+circleEnd.height/2)
                                    }
                                    item.update_crop_region()
                                    console.log("update_crop_region end done")
                                }
                            }
                        }
                    }
                }
            }
            //---------------- rightSide ----------------//
            Rectangle{
                width: parent.width/4
                height: parent.height - Screen.height*0.0888 //64-(8*4))
                color: MyStyle.colorBackground
                radius: Screen.width*0.00625 //12
                Column{
                    width: parent.width
                    height: parent.height
                    padding: Screen.height*0.01481 //16
                    spacing: Screen.height*0.01481 //16
                    HorizontalSegmentControl{
                        cellWidth: (parent.width-parent.padding*2-4*3)/4
                        text: ["تست مقادیر","فیش آیز","تصاویر","موقعیت"]
                        value:[0,0,1,0]
//                        isenabled:(projectName === "OD") ? [0,0,1,0] : [1,1,1,1]
                        anchors.horizontalCenter: parent.horizontalCenter
                        onClicked:{

                            RealtimeImageProvider.setCalibrationBgImageSize(bgPerspective.width, bgPerspective.height)

                            if(value[0] === 1) {
                                item.update_calibration_config_mode(false, false, false)
                                item.update_realtimeprovider_acting_mode(true,true,true)
                                buttonInVisibleClicked()
                                stackView.replace(boxController)
                            }

                            if(value[1] === 1){
                                buttonVisibleClicked()
                                stackView.replace(fishEyesControler)
                            }

                            if(value[2] === 1) {
                                RealtimeImageProvider.startCamera()
                                item.update_calibration_config_mode(true, false, false)
                                item.update_realtimeprovider_acting_mode(true,false,false)
                                buttonInVisibleClicked()
                                stackView.replace(calib)
                            }

                            if(value[3] === 1) {
                                buttonVisibleClicked()
                                stackView.replace(locationController)
                                buttonInVisibleClicked()
                                buttonLocationCalibrationClicked()
                            }
                        }
                    }
                    StackView{
                        id:stackView
                        width: parent.width- 2*parent.padding
                        height: parent.height - /*40*/ Screen.height*0.037 - parent.spacing - 2*parent.padding
                        initialItem: calib
                    }
                    Component{
                        id: boxController
                        Column{
                            BoxController{
                                width: stackView.width ; height: stackView.height
                                projectId : projectindex
                                calibrationMode: true
                                calibrationPage: true
                            }
                        }
                    }
                }
                Component{
                    id: fishEyesControler
                    FishEyesController{
                        width: stackView.width ; height: stackView.height
                        projectId : projectindex
                        calibrationMode: true
                        calibrationPage: true
                    }
                }
                Component{
                    id: locationController
                    LocationController{
                        width: stackView.width ; height: stackView.height
//                    LocationControllerComplite{
//                        width: stackView.width ; height: stackView.height
                    }
                }
                Component{
                    id: calib
                    Rectangle{
                        id:calibrect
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
                        width: stackView.width
                        height: stackView.height- Screen.height*0.0888 //64-(8*4))
                        color: MyStyle.colorBackground
                        radius: Screen.width*0.00625 //12
                        clip: true
                        Column{
                            width: parent.width
                            spacing: Screen.height*0.00833 //16
                            Rectangle{
                                width: parent.width
                                height: Screen.height*0.0222 //24
                                color: "transparent"
                                Text {
                                    text: "Image Correction"
                                    color: MyStyle.colorText
                                    font.pixelSize: Screen.width*0.00833 //16
                                    font.styleName: "Medium"
                                    anchors{
                                        left: parent.left
                                        verticalCenter: parent.verticalCenter
                                    }
                                }
                            }
                            SegmentDesk{
                                id:cameratype
                                heightSegmentControl: Screen.height*0.037 //40
                                widthSegmentControl: parent.width/2.5
                                anchors.horizontalCenter: parent.horizontalCenter

                                onBtnVisibleClicked : {
                                    buttonVisibleTableClicked()
                                    calibrect.load_sphericalmat_visible_calibration()
                                    calibrect.get_sphericalmat_visible_calibration()
                                    calibrect.load_distortioncoef_visible_calibration()
                                    calibrect.get_distortioncoef_visible_calibration()
                                    calibrect.load_cropregion_visible_calibration()
                                    calibrect.get_cropregion_visible_calibration()
                                    calibrect.get_perspective_visible_calibration()
                                    calibrect.load_perspective_visible_calibration()
                                    calibrect.load_rotationflip_visible_calibration()
                                    calibrect.get_rotationflip_visible_calibration()

                                }

                                onBtnInvisibleClicked : {
                                    console.log("cameratype.cameratype = "+cameratype.cameratype)
                                    buttonInVisibleClicked()
                                    calibrect.load_sphericalmat_calibration()
                                    calibrect.get_sphericalmat_calibration()
                                    calibrect.load_cropregion_calibration()
                                    calibrect.get_cropregion_calibration()
                                    calibrect.load_perspective_calibration()
                                    calibrect.get_perspective_calibration()
                                    calibrect.load_rotationflip_calibration()
                                    calibrect.get_rotationflip_calibration()
                                    calibrect.load_distortioncoef_calibration()
                                    calibrect.get_distortioncoef_calibration()
                                    item.cameratypechanged(cameratype.cameratype)
                                }

                                onBtnClicked: {
                                }
                                Component.onCompleted: {
                                    console.log("camera type oncomplete")
                                    calibrect.load_sphericalmat_calibration()
                                    calibrect.load_cropregion_calibration()
                                    calibrect.load_perspective_calibration()
                                    calibrect.load_rotationflip_calibration()
                                    calibrect.load_distortioncoef_calibration()
                                }
                            }

                            Column{
                                width: parent.width
                                spacing: Screen.height*0.00833 //16
                                Rectangle{
                                    width: parent.width
                                    height: Screen.height*0.0222 //24
                                    color: "transparent"
                                    Text {
                                        text: "Spherical"
                                        color: MyStyle.colorText
                                        font.pixelSize: Screen.width*0.00833 //16
                                        anchors{
                                            left: parent.left
                                            verticalCenter: parent.verticalCenter
                                        }
                                    }
                                }

                                Grid {
                                    id: spherdist
                                    columns: 3
                                    spacing: 4
                                    anchors.horizontalCenter: parent.horizontalCenter

                                    function close_crop_perspective () {
                                        boxContentsCrop.state = "close"
                                        boxContentsPerspective.state = "close"
                                        item.update_calibration_config_mode(true, false, false)
                                        item.update_realtimeprovider_acting_mode(true,false,false)
                                    }


                                    MyTextField{
                                        id:fx
                                        validator: RegExpValidator { regExp: /-?[0-9]+\.[0-9]+/ }
                                        text: ""
                                        width: Screen.width*0.0333 //64
                                        height: Screen.height*0.0333 //36

                                        onActiveFocusChanged: {
                                            spherdist.close_crop_perspective()
                                            if (!activeFocus) RealtimeImageProvider.setMTX(fx.text,c1_r2.text,cx.text,c2_r1.text,fy.text,cy.text,c3_r1.text,c3_r2.text,c3_r3.text)

                                        }

                                    }
                                    MyTextField{
                                        id:c1_r2
                                        validator: RegExpValidator { regExp: /-?[0-9]+\.[0-9]+/ }
                                        text: ""
                                        width: Screen.width*0.0333 //64
                                        height: Screen.height*0.0333 //36
                                        onActiveFocusChanged: {
                                            spherdist.close_crop_perspective()
                                            if (!activeFocus) RealtimeImageProvider.setMTX(fx.text,c1_r2.text,cx.text,c2_r1.text,fy.text,cy.text,c3_r1.text,c3_r2.text,c3_r3.text)

                                        }
                                    }
                                    MyTextField{
                                        id:cx
                                        validator: RegExpValidator { regExp: /-?[0-9]+\.[0-9]+/ }
                                        text: ""
                                        width: Screen.width*0.0333 //64
                                        height: Screen.height*0.0333 //36
                                        onActiveFocusChanged: {
                                            spherdist.close_crop_perspective()
                                            if (!activeFocus) RealtimeImageProvider.setMTX(fx.text,c1_r2.text,cx.text,c2_r1.text,fy.text,cy.text,c3_r1.text,c3_r2.text,c3_r3.text)

                                        }
                                    }
                                    MyTextField{
                                        id:c2_r1
                                        validator: RegExpValidator { regExp: /-?[0-9]+\.[0-9]+/ }
                                        text: ""
                                        width: Screen.width*0.0333 //64
                                        height: Screen.height*0.0333 //36
                                        onActiveFocusChanged: {
                                            spherdist.close_crop_perspective()
                                            if (!activeFocus) RealtimeImageProvider.setMTX(fx.text,c1_r2.text,cx.text,c2_r1.text,fy.text,cy.text,c3_r1.text,c3_r2.text,c3_r3.text)

                                        }
                                    }
                                    MyTextField{
                                        id:fy
                                        validator: RegExpValidator { regExp: /-?[0-9]+\.[0-9]+/ }
                                        text: ""
                                        width: Screen.width*0.0333 //64
                                        height: Screen.height*0.0333 //36
                                        onActiveFocusChanged: {
                                            spherdist.close_crop_perspective()
                                            if (!activeFocus) RealtimeImageProvider.setMTX(fx.text,c1_r2.text,cx.text,c2_r1.text,fy.text,cy.text,c3_r1.text,c3_r2.text,c3_r3.text)

                                        }
                                    }
                                    MyTextField{
                                        id:cy
                                        validator: RegExpValidator { regExp: /-?[0-9]+\.[0-9]+/ }
                                        text: ""
                                        width: Screen.width*0.0333 //64
                                        height: Screen.height*0.0333 //36
                                        onActiveFocusChanged: {
                                            spherdist.close_crop_perspective()
                                            if (!activeFocus) RealtimeImageProvider.setMTX(fx.text,c1_r2.text,cx.text,c2_r1.text,fy.text,cy.text,c3_r1.text,c3_r2.text,c3_r3.text)

                                        }
                                    }
                                    MyTextField{
                                        id:c3_r1
                                        validator: RegExpValidator { regExp: /-?[0-9]+\.[0-9]+/ }
                                        text: ""
                                        width: Screen.width*0.0333 //64
                                        height: Screen.height*0.0333 //36
                                        onActiveFocusChanged: {
                                            spherdist.close_crop_perspective()
                                            if (!activeFocus) RealtimeImageProvider.setMTX(fx.text,c1_r2.text,cx.text,c2_r1.text,fy.text,cy.text,c3_r1.text,c3_r2.text,c3_r3.text)

                                        }
                                    }
                                    MyTextField{
                                        id:c3_r2
                                        validator: RegExpValidator { regExp: /-?[0-9]+\.[0-9]+/ }
                                        text: ""
                                        width: Screen.width*0.0333 //64
                                        height: Screen.height*0.0333 //36
                                        onActiveFocusChanged: {
                                            spherdist.close_crop_perspective()
                                            if (!activeFocus) RealtimeImageProvider.setMTX(fx.text,c1_r2.text,cx.text,c2_r1.text,fy.text,cy.text,c3_r1.text,c3_r2.text,c3_r3.text)

                                        }
                                    }
                                    MyTextField{
                                        id:c3_r3
                                        validator: RegExpValidator { regExp: /-?[0-9]+\.[0-9]+/ }
                                        text: ""
                                        width: Screen.width*0.0333 //64
                                        height: Screen.height*0.0333 //36
                                        onActiveFocusChanged: {
                                            spherdist.close_crop_perspective()
                                            if (!activeFocus) RealtimeImageProvider.setMTX(fx.text,c1_r2.text,cx.text,c2_r1.text,fy.text,cy.text,c3_r1.text,c3_r2.text,c3_r3.text)

                                        }
                                    }
                                }
                                Grid {
                                    spacing: 4
                                    columns: 4
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    MyTextField{
                                        id:k1
                                        validator: RegExpValidator { regExp: /-?[0-9]+\.[0-9]+/ }
                                        text: ""
                                        width: Screen.width*0.0333 //64
                                        height: Screen.height*0.0333 //36
                                        onActiveFocusChanged: {
                                            spherdist.close_crop_perspective()
                                            if (!activeFocus) RealtimeImageProvider.setK(k1.text,k2.text,k3.text,p1.text)

                                        }
                                    }
                                    MyTextField{
                                        id:k2
                                        validator: RegExpValidator { regExp: /-?[0-9]+\.[0-9]+/ }
                                        text: ""
                                        width: Screen.width*0.0333 //64
                                        height: Screen.height*0.0333 //36
                                        onActiveFocusChanged: {
                                            spherdist.close_crop_perspective()
                                            if (!activeFocus) RealtimeImageProvider.setK(k1.text,k2.text,k3.text,p1.text)

                                        }
                                    }
                                    MyTextField{
                                        id:k3
                                        validator: RegExpValidator { regExp: /-?[0-9]+\.[0-9]+/ }
                                        text: ""
                                        width: Screen.width*0.0333 //64
                                        height: Screen.height*0.0333 //36
                                        onActiveFocusChanged: {
                                            spherdist.close_crop_perspective()
                                            if (!activeFocus) RealtimeImageProvider.setK(k1.text,k2.text,k3.text,p1.text)

                                        }
                                    }
                                    MyTextField{
                                        id:p1
                                        validator: RegExpValidator { regExp: /-?[0-9]+\.[0-9]+/ }
                                        text: ""
                                        width: Screen.width*0.0333 //64
                                        height: Screen.height*0.0333 //36
                                        onActiveFocusChanged: {
                                            spherdist.close_crop_perspective()
                                            if (!activeFocus) RealtimeImageProvider.setK(k1.text,k2.text,k3.text,p1.text)

                                        }
                                    }
                                }
                            }
                            Rectangle{//Divider
                                width: parent.width
                                height: Screen.height*0.000925 + 1 //1
                                color: MyStyle.colorNeutral
                                opacity: 0.5
                            }
                            Column{
                                width: parent.width
                                spacing: Screen.height*0.0074 //8
                                Rectangle{
                                    width: parent.width
                                    height: Screen.height*0.0222 //24
                                    color: "transparent"
                                    Text {
                                        text: "Crop region"
                                        color: MyStyle.colorText
                                        font.pixelSize: Screen.width*0.00833 //16
                                        anchors{
                                            left: parent.left
                                            verticalCenter: parent.verticalCenter
                                        }
                                    }
                                    MyIcon {
                                        id: iconAccordion1
                                        sourceIcon: "qrc:/icons/down.svg"
                                        sizeIcon: Screen.width*0.00833 //16
                                        anchors.right: parent.right
                                        anchors.rightMargin: Screen.width*0.00416 //8
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    MouseArea{
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {

                                            cropConfigMode = (boxContentsCrop.state === "open")? false : true
                                            boxContentsCrop.state = (boxContentsCrop.state === "open") ? "close" : "open"
                                            boxContentsPerspective.state = "close"

                                            item.update_calibration_config_mode(false, cropConfigMode, false)

                                            if(cropConfigMode === true ) {
                                                //only remove distortion
                                                item.update_realtimeprovider_acting_mode(true,false,false)
                                                //item.update_crop_region()
                                            }
                                            else{
                                                //remove distortion - crop - remove perspective done
                                                item.update_realtimeprovider_acting_mode(true,true,true)
                                            }

                                        }
                                    }
                                }
                                Column{
                                    id: boxContentsCrop
                                    width: parent.width
                                    state: "close"
                                    Row{
                                        width: parent.width
                                        height: Screen.height*0.0592 //64
                                        Rectangle{
                                            width: parent.width*2/5
                                            height: parent.height
                                            color: "transparent"
                                            Row{
                                                height: Screen.height*0.0333 //36
                                                spacing: Screen.width*0.00208 //4
                                                anchors{
                                                    top: parent.top
                                                    topMargin: Screen.height*0.0074 //8
                                                }
                                                Text {
                                                    text: "("
                                                    color: MyStyle.colorText
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    font.pixelSize: Screen.width*0.0104 //20
                                                    font.styleName: "Bold"
                                                }

                                                MyTextField{
                                                    id: topLeftX
                                                    validator: RegExpValidator { regExp: /[0-9]+/ }
                                                    text: (showVisibleTableCamera) ? item.cropregion_xStartVisible : item.cropregion_xStart
                                                    enabled: false
                                                    width: Screen.width*0.0333 //64
                                                    height: Screen.height*0.0333 //36
                                                }
                                                Text {
                                                    text: ","
                                                    color: MyStyle.colorText
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    font.pixelSize: Screen.width*0.0104 //20
                                                    font.styleName: "Bold"
                                                }
                                                MyTextField{
                                                    id: topLeftY
                                                    validator: RegExpValidator { regExp: /[0-9]+/ }
                                                    text: (showVisibleTableCamera) ? item.cropregion_yStartVisible : item.cropregion_yStart
                                                    enabled: false
                                                    width: Screen.width*0.0333 //64
                                                    height: Screen.height*0.0333 //36

                                                }
                                                Text {
                                                    text: ")"
                                                    color: MyStyle.colorText
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    font.pixelSize: Screen.width*0.0104 //20
                                                    font.styleName: "Bold"
                                                }
                                            }
                                        }
                                        Rectangle{
                                            width: parent.width/5
                                            height: parent.height
                                            color: "transparent"
                                            MyIcon {
                                                sourceIcon: "qrc:/icons/cropArea.svg"
                                                sizeIcon: parent.height - Screen.height*0.0222 //24
                                                colorIcon: MyStyle.colorText
                                                anchors.centerIn: parent
                                            }
                                        }
                                        Rectangle{
                                            width: parent.width*2/5
                                            height: parent.height
                                            color: "transparent"
                                            Row{
                                                height: Screen.height*0.0333 //36
                                                spacing: Screen.width*0.00208 //4
                                                anchors{
                                                    bottom: parent.bottom
                                                    bottomMargin: Screen.height*0.0074 //8
                                                }
                                                Text {
                                                    text: "("
                                                    color: MyStyle.colorText
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    font.pixelSize: Screen.width*0.0104 //20
                                                    font.styleName: "Bold"
                                                }
                                                MyTextField{
                                                    id: bottomRightX
                                                    validator: RegExpValidator { regExp: /[0-9]+/ }
                                                    text: (showVisibleTableCamera) ? item.cropregion_xEndVisible : item.cropregion_xEnd
                                                    enabled: false
                                                    width: Screen.width*0.0333 //64
                                                    height: Screen.height*0.0333 //36
                                                }
                                                Text {
                                                    text: ","
                                                    color: MyStyle.colorText
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    font.pixelSize: Screen.width*0.0104 //20
                                                    font.styleName: "Bold"
                                                }
                                                MyTextField{
                                                    id: bottomRightY
                                                    validator: RegExpValidator { regExp: /[0-9]+/ }
                                                    text : (showVisibleTableCamera) ? item.cropregion_yEndVisible : item.cropregion_yEnd
                                                    enabled: false
                                                    width: Screen.width*0.0333 //64
                                                    height: Screen.height*0.0333 //36
                                                }
                                                Text {
                                                    text: ")"
                                                    color: MyStyle.colorText
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    font.pixelSize: Screen.width*0.0104 //20
                                                    font.styleName: "Bold"
                                                }
                                            }
                                        }
                                    }
                                    states: [
                                        State {
                                            name: "open"
                                            PropertyChanges { target: iconAccordion1; rotation: 180 }
                                            PropertyChanges { target: boxContentsCrop; opacity: 1  }
                                            PropertyChanges { target: boxContentsCrop; visible: true  }
                                        },
                                        State {
                                            name: "close"
                                            PropertyChanges { target: iconAccordion1; rotation: 0 }
                                            PropertyChanges { target: boxContentsCrop; opacity: 0  }
                                            PropertyChanges { target: boxContentsCrop; visible: false  }
                                        }
                                    ]
                                    transitions: [
                                        Transition {
                                            from: "open"
                                            to: "close"

                                            SequentialAnimation{
                                                NumberAnimation {
                                                    target: iconAccordion1
                                                    property: "rotation"
                                                    duration: 350
                                                    easing.type: Easing.InOutQuart
                                                }
                                                NumberAnimation {
                                                    target: boxContentsCrop
                                                    property: "opacity"
                                                    duration: 350
                                                    easing.type: Easing.InOutQuart
                                                }
                                                NumberAnimation {
                                                    target: boxContentsCrop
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
                                                    target: iconAccordion1
                                                    property: "rotation"
                                                    duration: 350
                                                    easing.type: Easing.InOutQuart
                                                }
                                                NumberAnimation {
                                                    target: boxContentsCrop
                                                    property: "visible"
                                                    duration: 0
                                                }
                                                NumberAnimation {
                                                    target: boxContentsCrop
                                                    property: "opacity"
                                                    duration: 350
                                                    easing.type: Easing.InOutQuart
                                                }
                                            }
                                        }
                                    ]
                                }
                            }
                            Rectangle{//Divider
                                width: parent.width
                                height: Screen.height*0.000925 + 1 //1
                                color: MyStyle.colorNeutral
                                opacity: 0.5
                            }
                            Column{
                                width: parent.width
                                spacing: Screen.height*0.0074 //8
                                Rectangle{
                                    width: parent.width
                                    height: Screen.height*0.0222 //24
                                    color: "transparent"
                                    Text {
                                        text: "Perspective"
                                        color: MyStyle.colorText
                                        font.pixelSize: Screen.width*0.00833 //16
                                        anchors{
                                            left: parent.left
                                            verticalCenter: parent.verticalCenter
                                        }
                                    }
                                    MyIcon {
                                        id: iconAccordion2
                                        sourceIcon: "qrc:/icons/down.svg"
                                        sizeIcon: Screen.width*0.00833 //16
                                        anchors.right: parent.right
                                        anchors.rightMargin: Screen.width*0.00416 //8
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            prespectiveConfigMode = (boxContentsPerspective.state === "open") ? false : true
                                            boxContentsPerspective.state = (boxContentsPerspective.state === "open") ? "close" : "open"
                                            boxContentsCrop.state = "close"
                                            item.update_calibration_config_mode(false, false, prespectiveConfigMode)
                                            if(prespectiveConfigMode === true ) {
                                                item.update_realtimeprovider_acting_mode(true,true,false)
                                            }
                                            else{
                                                item.update_realtimeprovider_acting_mode(true,true,true)
                                            }

                                        }
                                    }
                                }
                                Column{
                                    id: boxContentsPerspective
                                    width: parent.width
                                    state: "close"
                                    Row{
                                        width: parent.width
                                        height: Screen.height*0.0888 //96
                                        Rectangle{
                                            width: parent.width*2/5
                                            height: parent.height
                                            color: "transparent"
                                            Column{
                                                spacing: Screen.height*0.0074 //8
                                                anchors{
                                                    verticalCenter: parent.verticalCenter
                                                    right: parent.right
                                                }
                                                Row{
                                                    spacing: Screen.width*0.00208 //4
                                                    Text {
                                                        text: "("
                                                        color: MyStyle.colorText
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        font.pixelSize: Screen.width*0.0104 //20
                                                        font.styleName: "Bold"
                                                    }

                                                    MyTextField{
                                                        id:ptopLeftX
                                                        validator: RegExpValidator { regExp: /[0-9]+/ }
                                                        text: (showVisibleTableCamera) ? item.xVisible1 : item.x1
                                                        width: Screen.width*0.0333 //64
                                                        height: Screen.height*0.0333 //36
                                                    }
                                                    Text {
                                                        text: ","
                                                        color: MyStyle.colorText
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        font.pixelSize: Screen.width*0.0104 //20
                                                        font.styleName: "Bold"
                                                    }
                                                    MyTextField{
                                                        id:ptopLeftY
                                                        validator: RegExpValidator { regExp: /[0-9]+/ }
                                                        text: (showVisibleTableCamera) ? item.yVisible1 : item.y1
                                                        width: Screen.width*0.0333 //64
                                                        height: Screen.height*0.0333 //36
                                                    }
                                                    Text {
                                                        text: ")"
                                                        color: MyStyle.colorText
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        font.pixelSize: Screen.width*0.0104 //20
                                                        font.styleName: "Bold"
                                                    }
                                                }
                                                Row{
                                                    spacing: Screen.width*0.00208 //4
                                                    Text {
                                                        text: "("
                                                        color: MyStyle.colorText
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        font.pixelSize: Screen.width*0.0104 //20
                                                        font.styleName: "Bold"
                                                    }
                                                    MyTextField{
                                                        id:ptopRightX
                                                        validator: RegExpValidator { regExp: /[0-9]+/ }
                                                        text: (showVisibleTableCamera) ? item.xVisible4 : item.x4
                                                        width: Screen.width*0.0333 //64
                                                        height: Screen.height*0.0333 //36
                                                    }

                                                    Text {
                                                        text: ","
                                                        color: MyStyle.colorText
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        font.pixelSize: Screen.width*0.0104 //20
                                                        font.styleName: "Bold"
                                                    }
                                                    MyTextField{
                                                        id:ptopRightY
                                                        validator: RegExpValidator { regExp: /[0-9]+/ }
                                                        text: (showVisibleTableCamera) ? item.yVisible4 : item.y4
                                                        width: Screen.width*0.0333 //64
                                                        height: Screen.height*0.0333 //36
                                                    }
                                                    Text {
                                                        text: ")"
                                                        color: MyStyle.colorText
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        font.pixelSize: Screen.width*0.0104 //20
                                                        font.styleName: "Bold"
                                                    }
                                                }
                                            }
                                        }
                                        Rectangle{
                                            width: parent.width/5
                                            height: parent.height
                                            color: "transparent"
                                            MyIcon {
                                                sourceIcon: "qrc:/icons/4corner.svg"
                                                sizeIcon: parent.height - Screen.height*0.0222 //24
                                                colorIcon: MyStyle.colorText
                                                anchors.centerIn: parent
                                            }
                                        }
                                        Rectangle{
                                            width: parent.width*2/5
                                            height: parent.height
                                            color: "transparent"
                                            Column{
                                                spacing: Screen.height*0.0074 //8
                                                anchors{
                                                    verticalCenter: parent.verticalCenter
                                                    left: parent.left
                                                }
                                                Row{
                                                    spacing: Screen.width*0.00208 //4
                                                    Text {
                                                        text: "("
                                                        color: MyStyle.colorText
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        font.pixelSize: Screen.width*0.0104 //20
                                                        font.styleName: "Bold"
                                                    }
                                                    MyTextField{
                                                        id:pbottomLeftX
                                                        validator: RegExpValidator { regExp: /[0-9]+/ }
                                                        text: (showVisibleTableCamera) ? item.xVisible2 : item.x2
                                                        width: Screen.width*0.0333 //64
                                                        height: Screen.height*0.0333 //36
                                                    }
                                                    Text {
                                                        text: ","
                                                        color: MyStyle.colorText
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        font.pixelSize: Screen.width*0.0104 //20
                                                        font.styleName: "Bold"
                                                    }

                                                    MyTextField{
                                                        id:pbottomLeftY
                                                        validator: RegExpValidator { regExp: /[0-9]+/ }
                                                        text: (showVisibleTableCamera) ? item.yVisible2 : item.y2
                                                        width: Screen.width*0.0333 //64
                                                        height: Screen.height*0.0333 //36
                                                    }
                                                    Text {
                                                        text: ")"
                                                        color: MyStyle.colorText
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        font.pixelSize: Screen.width*0.0104 //20
                                                        font.styleName: "Bold"
                                                    }
                                                }
                                                Row{
                                                    spacing: Screen.width*0.00208 //4
                                                    Text {
                                                        text: "("
                                                        color: MyStyle.colorText
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        font.pixelSize: Screen.width*0.0104 //20
                                                        font.styleName: "Bold"
                                                    }
                                                    MyTextField{
                                                        id:pbottomRightX
                                                        validator: RegExpValidator { regExp: /[0-9]+/ }
                                                        text: (showVisibleTableCamera) ? item.xVisible3 : item.x3
                                                        width: Screen.width*0.0333 //64
                                                        height: Screen.height*0.0333 //36
                                                    }
                                                    Text {
                                                        text: ","
                                                        color: MyStyle.colorText
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        font.pixelSize: Screen.width*0.0104 //20
                                                        font.styleName: "Bold"
                                                    }
                                                    MyTextField{
                                                        id:pbottomRightY
                                                        validator: RegExpValidator { regExp: /[0-9]+/ }
                                                        text: (showVisibleTableCamera) ? item.yVisible3 : item.y3
                                                        width: Screen.width*0.0333 //64
                                                        height: Screen.height*0.0333 //36
                                                    }
                                                    Text {
                                                        text: ")"
                                                        color: MyStyle.colorText
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        font.pixelSize: Screen.width*0.0104 //20
                                                        font.styleName: "Bold"
                                                    }
                                                }
                                            }
                                        }
                                    }
                                    states: [
                                        State {
                                            name: "open"
                                            PropertyChanges { target: iconAccordion2; rotation: 180 }
                                            PropertyChanges { target: boxContentsPerspective; opacity: 1  }
                                            PropertyChanges { target: boxContentsPerspective; visible: true  }
                                        },
                                        State {
                                            name: "close"
                                            PropertyChanges { target: iconAccordion2; rotation: 0 }
                                            PropertyChanges { target: boxContentsPerspective; opacity: 0  }
                                            PropertyChanges { target: boxContentsPerspective; visible: false  }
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
                                                    target: boxContentsPerspective
                                                    property: "opacity"
                                                    duration: 350
                                                    easing.type: Easing.InOutQuart
                                                }
                                                NumberAnimation {
                                                    target: boxContentsPerspective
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
                                                    target: boxContentsPerspective
                                                    property: "visible"
                                                    duration: 0
                                                }
                                                NumberAnimation {
                                                    target: boxContentsPerspective
                                                    property: "opacity"
                                                    duration: 350
                                                    easing.type: Easing.InOutQuart
                                                }
                                            }
                                        }
                                    ]
                                }
                            }
                            Rectangle{//Divider
                                width: parent.width
                                height: Screen.height*0.000925 + 1 //1
                                color: MyStyle.colorNeutral
                                opacity: 0.5
                            }
                            Column{
                                width: parent.width
                                spacing: Screen.height*0.0074 //8
                                Rectangle{
                                    width: parent.width
                                    height: Screen.height*0.0222 //24
                                    color: "transparent"
                                    Text {
                                        text: "Rotate"
                                        color: MyStyle.colorText
                                        font.pixelSize: Screen.width*0.00833 //16
                                        anchors{
                                            left: parent.left
                                            verticalCenter: parent.verticalCenter
                                        }
                                    }
                                }
                                Row{
                                    height:  Screen.height*0.03888 //42
                                    spacing: Screen.width*0.00416 //8
                                    MyButtonToggle{
                                        id: rotate90
                                        widthButton: parent.height
                                        heightButton: parent.height
                                        anchors.verticalCenter: parent.verticalCenter
                                        sourceIcon: "qrc:/icons/rotate90.svg"
                                        sourceIconEnable: sourceIcon
                                        onBtnClicked:{
                                            rotate180.updatePressed(false)
                                            rotate_90.updatePressed(false)
                                            if (showVisibleTableCamera) {
                                                if(rotate90.pressedButton) {
                                                    VisibleImageProvider.setrotation(90)
                                                } else {
                                                    VisibleImageProvider.setrotation(0)
                                                }
                                                item.rotatevisible = VisibleImageProvider.getrotation()
                                            } else {
                                                if(rotate90.pressedButton) {
                                                    RealtimeImageProvider.setrotation(90)
                                                } else {
                                                    RealtimeImageProvider.setrotation(0)
                                                }
                                                item.rotate = RealtimeImageProvider.getrotation()
                                            }
                                        }
                                    }
                                    MyButtonToggle{
                                        id: rotate180
                                        widthButton: parent.height
                                        heightButton: parent.height
                                        anchors.verticalCenter: parent.verticalCenter
                                        sourceIcon: "qrc:/icons/rotate180.svg"
                                        sourceIconEnable: sourceIcon
                                        onBtnClicked:{
                                            rotate90.updatePressed(false)
                                            rotate_90.updatePressed(false)
                                            if (showVisibleTableCamera) {
                                                if(rotate180.pressedButton) {
                                                    VisibleImageProvider.setrotation(180)
                                                } else {
                                                    VisibleImageProvider.setrotation(0)
                                                }
                                                item.rotatevisible = VisibleImageProvider.getrotation()
                                            } else {
                                                if(rotate180.pressedButton) {
                                                    RealtimeImageProvider.setrotation(180)
                                                } else {
                                                    RealtimeImageProvider.setrotation(0)
                                                }
                                                item.rotate = RealtimeImageProvider.getrotation()
                                            }
                                        }
                                    }
                                    MyButtonToggle{
                                        id: rotate_90
                                        widthButton: parent.height
                                        heightButton: parent.height
                                        anchors.verticalCenter: parent.verticalCenter
                                        sourceIcon: "qrc:/icons/rotate-90.svg"
                                        sourceIconEnable: sourceIcon
                                        onBtnClicked:{
                                            rotate180.updatePressed(false)
                                            rotate90.updatePressed(false)
                                            if (showVisibleTableCamera) {
                                                if(rotate_90.pressedButton) {
                                                    VisibleImageProvider.setrotation(-90)
                                                } else {
                                                    VisibleImageProvider.setrotation(0)
                                                }
                                                item.rotatevisible = VisibleImageProvider.getrotation()
                                            } else {
                                                if(rotate_90.pressedButton) {
                                                    RealtimeImageProvider.setrotation(-90)
                                                } else {
                                                    RealtimeImageProvider.setrotation(0)
                                                }
                                                item.rotate = RealtimeImageProvider.getrotation()
                                            }
                                        }
                                    }
                                }
                            }
                            Rectangle{//Divider
                                width: parent.width
                                height: Screen.height*0.000925 + 1 //1
                                color: MyStyle.colorNeutral
                                opacity: 0.5
                            }
                            Column{
                                width: parent.width
                                spacing: Screen.height*0.0074 //8
                                Rectangle{
                                    width: parent.width
                                    height: Screen.height*0.0222 //24
                                    color: "transparent"
                                    Text {
                                        text: "Flip"
                                        color: MyStyle.colorText
                                        font.pixelSize: Screen.width*0.00833 //16
                                        anchors{
                                            left: parent.left
                                            verticalCenter: parent.verticalCenter
                                        }
                                    }
                                }
                                Row{
                                    height: Screen.height*0.03888 //42
                                    spacing: Screen.width*0.00416 //8
                                    MyButtonToggle{
                                        id:b_fliph
                                        widthButton: parent.height
                                        heightButton: parent.height
                                        anchors.verticalCenter: parent.verticalCenter
                                        sourceIcon: "qrc:/icons/flipHorizontal.svg"
                                        sourceIconEnable: sourceIcon
                                        pressedButton : fliph
                                        onBtnClicked:{
                                            if (showVisibleTableCamera) {
                                                item.fliphvisible=!(item.fliphvisible)
                                                VisibleImageProvider.setflip(item.fliphvisible,item.flipvvisible)
                                            } else {
                                                item.fliph=!(item.fliph)
                                                RealtimeImageProvider.setflip(item.fliph,item.flipv)
                                            }
                                        }
                                    }
                                    MyButtonToggle{
                                        id:b_flipv
                                        widthButton: parent.height
                                        heightButton: parent.height
                                        anchors.verticalCenter: parent.verticalCenter
                                        sourceIcon: "qrc:/icons/flipVertical.svg"
                                        sourceIconEnable: sourceIcon
                                        pressedButton : flipv
                                        onBtnClicked:{
                                            if (showVisibleTableCamera) {
                                                item.flipvvisible=!(item.flipvvisible)
                                                VisibleImageProvider.setflip(item.fliphvisibleh,item.fliphvisiblelipv)
                                            }else {
                                                item.flipv=!(item.flipv)
                                                RealtimeImageProvider.setflip(item.fliph,item.flipv)
                                            }
                                        }
                                    }
                                }
                            }
                            Rectangle{//Divider
                                width: parent.width
                                height: Screen.height*0.000925 + 1 //1
                                color: MyStyle.colorNeutral
                                opacity: 0.5
                            }

                            MyButton{
                                widthButton : parent.width
                                heightButton : Screen.height*0.027
                                textButton : "ذخیره"
                                onBtnClicked: {
                                    if (showVisibleTableCamera) {
                                        VisibleImageProvider.captureTable()
                                        DatabaseHandler.updateCropregionVisibleCalibration(item.cropregion_xStartVisible, item.cropregion_yStartVisible ,item.cropregion_xEndVisible , item.cropregion_yEndVisible,1);
                                        let errorcode=DatabaseHandler.updateSphericalmatVisibleCalibration(fx.text,c1_r2.text,cx.text,c2_r1.text,fy.text,cy.text,c3_r1.text,c3_r2.text,c3_r3.text,1);
                                        if(errorcode)
                                            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۸)")
                                        DatabaseHandler.updateRotationflipVisibleCalibration(item.rotatevisible,item.fliphvisible,item.flipvvisible,1);
                                        DatabaseHandler.updateDistortioncoefVisibleCalibration(k1.text,k2.text,k3.text,p1.text,"",1);
                                        DatabaseHandler.updatePerspectiveVisibleCalibration(ptopLeftX.text , ptopLeftY.text , ptopRightX.text , ptopRightY.text , pbottomLeftX.text , pbottomLeftY.text , pbottomRightX.text , pbottomRightY.text , 1) ;
                                    }
                                    else {
                                        let result=DatabaseHandler.updateCropregionCalibration(item.cropregion_xStart, item.cropregion_yStart ,item.cropregion_xEnd , item.cropregion_yEnd,item.cameratypevalue);
                                        if(result===-1)
                                            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۴۶)")

                                        result=DatabaseHandler.updateSphericalmatCalibration(fx.text,c1_r2.text,cx.text,c2_r1.text,fy.text,cy.text,c3_r1.text,c3_r2.text,c3_r3.text,cameratype.cameratype);
                                        if(result===-1)
                                            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۴۷)")

                                        result=DatabaseHandler.updateRotationflipCalibration(item.rotate,item.fliph,item.flipv,cameratype.cameratype);
                                        if(result===-1)
                                            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۴۸)")

                                        result=DatabaseHandler.updateDistortioncoefCalibration(k1.text,k2.text,k3.text,p1.text,"",cameratype.cameratype);
                                        if(result===-1)
                                            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۴۹)")

                                        result=DatabaseHandler.updatePerspectiveCalibration(ptopLeftX.text , ptopLeftY.text , ptopRightX.text , ptopRightY.text , pbottomLeftX.text , pbottomLeftY.text , pbottomRightX.text , pbottomRightY.text , cameratype.cameratype ) ;
                                        if(result===-1)
                                            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۰)")
                                    }
                                }
                            }

                            Rectangle{
                                width: 150
                                height: 150
                                color: MyStyle.colorBackground
                                visible:  (showVisibleTableCamera) ? true : false
                                //                                        anchors.verticalCenter: parent.verticalCenter
                                radius: Screen.width*0.00625 //12
                                Image{
                                    property int visibleTableCurrentFrameNumber: 0;

                                    id: tableShower
                                    width: parent.width
                                    height: parent.width
                                    anchors.centerIn: parent
                                    source: "image://VisibleImageProvider/table/" + tableShower.visibleCurrentFrameNumber

                                    Connections {
                                        target: VisibleImageProvider
                                        function onSignalNewTableReady() {
                                            tableShower.visibleTableCurrentFrameNumber += 1
                                        }
                                    }
                                    fillMode: Image.PreserveAspectFit
                                }
                            }
                        }

                        function load_sphericalmat_calibration(){
                            let sphericalmatdata= getSphericalmatCalibration(1)
                            item.sphericalmat[1]=JSON.parse(sphericalmatdata);
                            sphericalmatdata= getSphericalmatCalibration(2)
                            item.sphericalmat[2]=JSON.parse(sphericalmatdata);

                            fx.text=item.sphericalmat[cameratype.cameratype].Fx
                            c1_r2.text=item.sphericalmat[cameratype.cameratype].C1R2
                            cx.text=item.sphericalmat[cameratype.cameratype].CX
                            c2_r1.text=item.sphericalmat[cameratype.cameratype].C2R1
                            fy.text=item.sphericalmat[cameratype.cameratype].FY
                            cy.text=item.sphericalmat[cameratype.cameratype].CY
                            c3_r1.text=item.sphericalmat[cameratype.cameratype].C3R1
                            c3_r2.text=item.sphericalmat[cameratype.cameratype].C3R2
                            c3_r3.text=item.sphericalmat[cameratype.cameratype].C3R3
                        }

                        function load_sphericalmat_visible_calibration(){
                            let sphericalmatvisibledata= DatabaseHandler.getSphericalmatVisibleCalibration(1)
                            item.sphericalmatvisible[1]=JSON.parse(sphericalmatvisibledata);
                            sphericalmatvisibledata= DatabaseHandler.getSphericalmatVisibleCalibration(2)
                            item.sphericalmatvisible[2]=JSON.parse(sphericalmatvisibledata);

                            fx.text=item.sphericalmatvisible[1].Fx
                            c1_r2.text=item.sphericalmatvisible[1].C1R2
                            cx.text=item.sphericalmatvisible[1].CX
                            c2_r1.text=item.sphericalmatvisible[1].C2R1
                            fy.text=item.sphericalmatvisible[1].FY
                            cy.text=item.sphericalmatvisible[1].CY
                            c3_r1.text=item.sphericalmatvisible[1].C3R1
                            c3_r2.text=item.sphericalmatvisible[1].C3R2
                            c3_r3.text=item.sphericalmatvisible[1].C3R3
                        }

                        function get_sphericalmat_calibration(){
                            let oldcameratype=1+(cameratype.cameratype%2)
                            item.sphericalmat[oldcameratype].Fx=fx.text
                            item.sphericalmat[oldcameratype].C1R2=c1_r2.text
                            item.sphericalmat[oldcameratype].CX=cx.text
                            item.sphericalmat[oldcameratype].C2R1=c2_r1.text
                            item.sphericalmat[oldcameratype].FY=fy.text
                            item.sphericalmat[oldcameratype].CY= cy.text
                            item.sphericalmat[oldcameratype].C3R1= c3_r1.text
                            item.sphericalmat[oldcameratype].C3R2= c3_r2.text
                            item.sphericalmat[oldcameratype].C3R3=c3_r3.text

                            fx.text=item.sphericalmat[cameratype.cameratype].Fx
                            c1_r2.text=item.sphericalmat[cameratype.cameratype].C1R2
                            cx.text=item.sphericalmat[cameratype.cameratype].CX
                            c2_r1.text=item.sphericalmat[cameratype.cameratype].C2R1
                            fy.text=item.sphericalmat[cameratype.cameratype].FY
                            cy.text=item.sphericalmat[cameratype.cameratype].CY
                            c3_r1.text=item.sphericalmat[cameratype.cameratype].C3R1
                            c3_r2.text=item.sphericalmat[cameratype.cameratype].C3R2
                            c3_r3.text=item.sphericalmat[cameratype.cameratype].C3R3
                        }

                        function get_sphericalmat_visible_calibration(){
                            item.sphericalmatvisible[1].Fx=fx.text
                            item.sphericalmatvisible[1].C1R2=c1_r2.text
                            item.sphericalmatvisible[1].CX=cx.text
                            item.sphericalmatvisible[1].C2R1=c2_r1.text
                            item.sphericalmatvisible[1].FY=fy.text
                            item.sphericalmatvisible[1].CY= cy.text
                            item.sphericalmatvisible[1].C3R1= c3_r1.text
                            item.sphericalmatvisible[1].C3R2= c3_r2.text
                            item.sphericalmatvisible[1].C3R3=c3_r3.text

                            fx.text=item.sphericalmatvisible[1].Fx
                            c1_r2.text=item.sphericalmatvisible[1].C1R2
                            cx.text=item.sphericalmatvisible[1].CX
                            c2_r1.text=item.sphericalmatvisible[1].C2R1
                            fy.text=item.sphericalmatvisible[1].FY
                            cy.text=item.sphericalmatvisible[1].CY
                            c3_r1.text=item.sphericalmatvisible[1].C3R1
                            c3_r2.text=item.sphericalmatvisible[1].C3R2
                            c3_r3.text=item.sphericalmatvisible[1].C3R3
                        }

                        function load_cropregion_calibration(){
                            let cropregiondata= getCropregionCalibration(1)
                            item.cropregion[1]=JSON.parse(cropregiondata);
                            cropregiondata= getCropregionCalibration(2)
                            item.cropregion[2]=JSON.parse(cropregiondata);

                            cropregion_xStart = cropregion[cameratypevalue].TopLeftX
                            cropregion_yStart = cropregion[cameratypevalue].TopLeftY
                            cropregion_xEnd   = cropregion[cameratypevalue].BottomRightX
                            cropregion_yEnd   = cropregion[cameratypevalue].BottomRightY
                        }

                        function load_cropregion_visible_calibration(){
                            let cropregionvisibledata= DatabaseHandler.getCropregionVisibleCalibration(1)
                            item.cropregionvisible[1]=JSON.parse(cropregionvisibledata);
                            cropregionvisibledata= DatabaseHandler.getCropregionVisibleCalibration(2)
                            item.cropregionvisible[2]=JSON.parse(cropregionvisibledata);

                            cropregion_xStartVisible = cropregionvisible[1].TopLeftX
                            cropregion_yStartVisible = cropregionvisible[1].TopLeftY
                            cropregion_xEndVisible   = cropregionvisible[1].BottomRightX
                            cropregion_yEndVisible   = cropregionvisible[1].BottomRightY
                        }

                        function get_cropregion_calibration(){
                            let oldcameratype=1+(cameratype.cameratype%2)
                            item.cropregion[oldcameratype].TopLeftX=parseInt(item.xStart)
                            item.cropregion[oldcameratype].TopLeftY=parseInt(item.yStart)
                            item.cropregion[oldcameratype].BottomRightX=parseInt(item.xEnd)
                            item.cropregion[oldcameratype].BottomRightY=parseInt(item.yEnd)

                            item.xStart=item.cropregion[cameratype.cameratype].TopLeftX
                            item.yStart=item.cropregion[cameratype.cameratype].TopLeftY
                            item.xEnd=item.cropregion[cameratype.cameratype].BottomRightX
                            item.yEnd=item.cropregion[cameratype.cameratype].BottomRightY
                        }

                        function get_cropregion_visible_calibration(){
                            item.cropregionvisible[1].TopLeftX=parseInt(item.xStart)
                            item.cropregionvisible[1].TopLeftY=parseInt(item.yStart)
                            item.cropregionvisible[1].BottomRightX=parseInt(item.xEnd)
                            item.cropregionvisible[1].BottomRightY=parseInt(item.yEnd)

                            item.xStart=item.cropregionvisible[1].TopLeftX
                            item.yStart=item.cropregionvisible[1].TopLeftY
                            item.xEnd=item.cropregionvisible[1].BottomRightX
                            item.yEnd=item.cropregionvisible[1].BottomRightY
                        }

                        function load_perspective_calibration(){
                            item.x1=item.perspective[cameratype.cameratype].TopLeftX
                            item.y1=item.perspective[cameratype.cameratype].TopLeftY
                            item.x4=item.perspective[cameratype.cameratype].TopRightX
                            item.y4=item.perspective[cameratype.cameratype].TopRightY
                            item.x2=item.perspective[cameratype.cameratype].BottomLeftX
                            item.y2=item.perspective[cameratype.cameratype].BottomLeftY
                            item.x3=item.perspective[cameratype.cameratype].BottomRightX
                            item.y3=item.perspective[cameratype.cameratype].BottomRightY
                        }

                        function load_perspective_visible_calibration(){
                            item.xVisible1=item.perspectivevisible[1].TopLeftX
                            item.yVisible1=item.perspectivevisible[1].TopLeftY
                            item.xVisible4=item.perspectivevisible[1].TopRightX
                            item.yVisible4=item.perspectivevisible[1].TopRightY
                            item.xVisible2=item.perspectivevisible[1].BottomLeftX
                            item.yVisible2=item.perspectivevisible[1].BottomLeftY
                            item.xVisible3=item.perspectivevisible[1].BottomRightX
                            item.yVisible3=item.perspectivevisible[1].BottomRightY
                        }


                        function get_perspective_calibration(){
                            let oldcameratype=1+(cameratype.cameratype%2)
                            item.perspective[oldcameratype].TopLeftX=item.x1
                            item.perspective[oldcameratype].TopLeftY=item.y1
                            item.perspective[oldcameratype].TopRightX=item.x4
                            item.perspective[oldcameratype].TopRightY=item.y4
                            item.perspective[oldcameratype].BottomLeftX=item.x2
                            item.perspective[oldcameratype].BottomLeftY=item.y2
                            item.perspective[oldcameratype].BottomRightX=item.x3
                            item.perspective[oldcameratype].BottomRightY=item.y3

                            item.x1=item.perspective[cameratype.cameratype].TopLeftX
                            item.y1=item.perspective[cameratype.cameratype].TopLeftY
                            item.x4=item.perspective[cameratype.cameratype].TopRightX
                            item.y4=item.perspective[cameratype.cameratype].TopRightY
                            item.x2=item.perspective[cameratype.cameratype].BottomLeftX
                            item.y2=item.perspective[cameratype.cameratype].BottomLeftY
                            item.x3=item.perspective[cameratype.cameratype].BottomRightX
                            item.y3=item.perspective[cameratype.cameratype].BottomRightY

                        }

                        function get_perspective_visible_calibration(){
                            item.perspectivevisible[1].TopLeftX=item.xVisible1
                            item.perspectivevisible[1].TopLeftY=item.yVisible1
                            item.perspectivevisible[1].TopRightX=item.xVisible4
                            item.perspectivevisible[1].TopRightY=item.yVisible4
                            item.perspectivevisible[1].BottomLeftX=item.xVisible2
                            item.perspectivevisible[1].BottomLeftY=item.yVisible2
                            item.perspectivevisible[1].BottomRightX=item.xVisible3
                            item.perspectivevisible[1].BottomRightY=item.yVisible3

                            item.xVisible1=item.perspectivevisible[1].TopLeftX
                            item.yVisible1=item.perspectivevisible[1].TopLeftY
                            item.xVisible4=item.perspectivevisible[1].TopRightX
                            item.yVisible4=item.perspectivevisible[1].TopRightY
                            item.xVisible2=item.perspectivevisible[1].BottomLeftX
                            item.yVisible2=item.perspectivevisible[1].BottomLeftY
                            item.xVisible3=item.perspectivevisible[1].BottomRightX
                            item.yVisible3=item.perspectivevisible[1].BottomRightY
                        }

                        function load_distortioncoef_calibration(){
                            let distortioncoefdata= getDistortioncoefCalibration(1)
                            item.distortioncoef[1]=JSON.parse(distortioncoefdata);
                            distortioncoefdata= getDistortioncoefCalibration(2)
                            item.distortioncoef[2]=JSON.parse(distortioncoefdata);
                            k1.text=item.distortioncoef[cameratype.cameratype].K1
                            k2.text=item.distortioncoef[cameratype.cameratype].K2
                            k3.text=item.distortioncoef[cameratype.cameratype].K3
                            p1.text=item.distortioncoef[cameratype.cameratype].P1
                        }

                        function load_distortioncoef_visible_calibration(){
                            let distortioncoefvisibledata= DatabaseHandler.getDistortioncoefVisibleCalibration(1)
                            item.distortioncoefvisible[1]=JSON.parse(distortioncoefvisibledata);
                            distortioncoefvisibledata= DatabaseHandler.getDistortioncoefVisibleCalibration(2)
                            item.distortioncoefvisible[2]=JSON.parse(distortioncoefvisibledata);
                            k1.text=item.distortioncoefvisible[1].K1
                            k2.text=item.distortioncoefvisible[1].K2
                            k3.text=item.distortioncoefvisible[1].K3
                            p1.text=item.distortioncoefvisible[1].P1
                        }

                        function get_distortioncoef_calibration(){
                            let oldcameratype=1+(cameratype.cameratype%2)
                            item.distortioncoef[oldcameratype].K1=k1.text
                            item.distortioncoef[oldcameratype].K2=k2.text
                            item.distortioncoef[oldcameratype].K3=k3.text
                            item.distortioncoef[oldcameratype].P1=p1.text

                            k1.text=item.distortioncoef[cameratype.cameratype].K1
                            k2.text=item.distortioncoef[cameratype.cameratype].K2
                            k3.text=item.distortioncoef[cameratype.cameratype].K3
                            p1.text=item.distortioncoef[cameratype.cameratype].P1
                        }

                        function get_distortioncoef_visible_calibration(){
                            item.distortioncoefvisible[1].K1=k1.text
                            item.distortioncoefvisible[1].K2=k2.text
                            item.distortioncoefvisible[1].K3=k3.text
                            item.distortioncoefvisible[1].P1=p1.text

                            k1.text=item.distortioncoefvisible[1].K1
                            k2.text=item.distortioncoefvisible[1].K2
                            k3.text=item.distortioncoefvisible[1].K3
                            p1.text=item.distortioncoefvisible[1].P1
                        }


                        function load_rotationflip_calibration(){
                            let rotationflipdata= getRotationflipCalibration(1)
                            item.rotationflip[1]=JSON.parse(rotationflipdata);
                            rotationflipdata= getRotationflipCalibration(2)
                            item.rotationflip[2]=JSON.parse(rotationflipdata);

                            item.rotate=item.rotationflip[cameratype.cameratype].Rotate
                            console.log("Rotate : " + item.rotate)

                            if(item.rotate === -1 )
                            {
                                rotate180.updatePressed(false);
                                rotate90.updatePressed(false);
                                rotate_90.updatePressed(false);
                            }
                            else if(item.rotate === 0 )
                            {
                                rotate180.updatePressed(false);
                                rotate90.updatePressed(true);
                                rotate_90.updatePressed(false);
                                RealtimeImageProvider.setrotation(90)
                            }
                            else if(item.rotate === 1 )
                            {
                                rotate180.updatePressed(true);
                                rotate90.updatePressed(false);
                                rotate_90.updatePressed(false);
                                RealtimeImageProvider.setrotation(180)
                            }
                            else if(item.rotate === 2 )
                            {
                                rotate180.updatePressed(false);
                                rotate90.updatePressed(false);
                                rotate_90.updatePressed(true);
                                RealtimeImageProvider.setrotation(-90)
                            }


                            item.fliph=item.rotationflip[cameratype.cameratype].FlipH

                            if(item.fliph) b_fliph.updatePressed(true)
                            else           b_fliph.updatePressed(false)
                            item.flipv=item.rotationflip[cameratype.cameratype].FlipV

                            if(item.flipv) b_flipv.updatePressed(true)
                            else           b_flipv.updatePressed(false)

                            RealtimeImageProvider.setflip(item.fliph,item.flipv)

                        }

                        function load_rotationflip_visible_calibration(){
                            let rotationflipvisibledata= getRotationflipVisibleCalibration(1)
                            item.rotationflipvisible[1]=JSON.parse(rotationflipvisibledata);
                            rotationflipvisibledata= getRotationflipVisibleCalibration(2)
                            item.rotationflipvisible[2]=JSON.parse(rotationflipvisibledata);

                            item.rotatevisible=item.rotationflipvisible[1].Rotate
                            console.log("Rotate Visible : " + item.rotatevisible)

                            if(item.rotatevisible === -1 )
                            {
                                rotate180.updatePressed(false);
                                rotate90.updatePressed(false);
                                rotate_90.updatePressed(false);
                            }
                            else if(item.rotatevisible === 0 )
                            {
                                rotate180.updatePressed(false);
                                rotate90.updatePressed(true);
                                rotate_90.updatePressed(false);
                                VisibleImageProvider.setrotation(90)
                            }
                            else if(item.rotatevisible === 1 )
                            {
                                rotate180.updatePressed(true);
                                rotate90.updatePressed(false);
                                rotate_90.updatePressed(false);
                                VisibleImageProvider.setrotation(180)
                            }
                            else if(item.rotatevisible === 2 )
                            {
                                rotate180.updatePressed(false);
                                rotate90.updatePressed(false);
                                rotate_90.updatePressed(true);
                                VisibleImageProvider.setrotation(-90)
                            }

                            item.fliphvisible=item.rotationflipvisible[1].FlipH

                            if(item.fliphvisible) b_fliph.updatePressed(true)
                            else           b_fliph.updatePressed(false)
                            item.flipvvisible=item.rotationflipvisible[1].FlipV

                            if(item.flipvvisible) b_flipv.updatePressed(true)
                            else           b_flipv.updatePressed(false)

                            VisibleImageProvider.setflip(item.fliphvisible,item.flipvvisible)
                        }

                        function get_rotationflip_calibration(){
                            let oldcameratype=1+(cameratype.cameratype%2)
                            item.rotationflip[oldcameratype].Rotate=item.rotate
                            item.rotationflip[oldcameratype].FlipH=item.fliph
                            item.rotationflip[oldcameratype].FlipV=item.flipv

                            item.rotate=item.rotationflip[cameratype.cameratype].Rotate
                            item.fliph=item.rotationflip[cameratype.cameratype].FlipH
                            item.flipv=item.rotationflip[cameratype.cameratype].FlipV
                        }

                        function get_rotationflip_visible_calibration(){
                            item.rotationflipvisible[1].Rotate=item.rotatevisible
                            item.rotationflipvisible[1].FlipH=item.fliphvisible
                            item.rotationflipvisible[1].FlipV=item.flipvvisible

                            item.rotatevisible=item.rotationflipvisible[1].Rotate
                            item.fliphvisible=item.rotationflipvisible[1].FlipH
                            item.flipvvisible=item.rotationflipvisible[1].FlipV
                        }
                    }
                }
            }
        }
    }
}

