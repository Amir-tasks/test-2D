import QtQuick 2.15
import QtQuick.Controls 2.5
import QtQuick.Controls.Material 2.3
import QtQuick.Layouts 1.3
import QtQuick.Window 2.15
import QtGraphicalEffects 1.15
import QtQuick.Shapes 1.15
import "qrc:/Component/Base"
import "qrc:/Component/Combination"
import "qrc:/"

Item {

    id: boxDetail
    anchors.leftMargin: Screen.width*0.00416 //8
    anchors.topMargin: Screen.height*0.0074 //8
    property int heightBox: Screen.height*0.025 + Screen.height*0.01481 //16

    property var locationdata: getLocationCalibration()
    property var location:JSON.parse(locationdata)


    function getLocationCalibration(){
        let result=DatabaseHandler.getLocationcoefCalibration()
        if(result===-1){
            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۴۰)")
            return null
        }
        return result
    }

    function load_location_calibration(){
        let locationdata= getLocationCalibration()
        boxDetail.location=JSON.parse(locationdata);

        minObjectX.text=boxDetail.location.MinObjectX
        minObjectY.text=boxDetail.location.MinObjectY
        maxObjectX.text=boxDetail.location.MaxObjectX
        maxObjectY.text=boxDetail.location.MaxObjectY
        objectX.text=boxDetail.location.ObjectX
        objectY.text=boxDetail.location.ObjectY
    }

//    function get_location_calibration(){
//        boxDetail.location.MinObjectX=minObjectX.text
//        boxDetail.location.MinObjectY=minObjectY.text
//        boxDetail.location.MaxObjectX=maxObjectX.text
//        boxDetail.location.MaxObjectY=maxObjectY.text
//        boxDetail.location.ObjectX=objectX.text
//        boxDetail.location.ObjectY= objectY.text

//        minObjectX.text=boxDetail.location[1].MinObjectX
//        minObjectY.text=boxDetail.location[1].MinObjectY
//        maxObjectX.text=boxDetail.location[1].MaxObjectX
//        maxObjectY.text=boxDetail.location[1].MaxObjectY
//        objectX.text=boxDetail.location[1].ObjectX
//        objectY.text=boxDetail.location[1].ObjectY

//    }


    Component.onCompleted: {
        boxDetail.load_location_calibration()
    }


    Column {
        id:  mainColumn
        width: parent.width - Screen.width*0.01666 //32
        spacing: Screen.height*0.01481 //16
        rightPadding: Screen.width*0.0083 //16
        leftPadding: Screen.width*0.0083 //16
        topPadding: Screen.height*0.01481 //16
        bottomPadding: Screen.height*0.01481 //16

        Column {
            width: parent.width
            spacing: 2*Screen.height*0.0074 //8
            Rectangle{
                width: parent.width
                height: Screen.height*0.0222 //24
                color: "transparent"
                Text {
                    text: "کالیبریشن مکانی"
                    color: MyStyle.colorText
                    font.pixelSize: Screen.width*0.00833 //16
                    anchors{
                        left: parent.left
                        verticalCenter: parent.verticalCenter
                    }
                }
                MyIcon {
                    id: iconAccordion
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
                        boxContentsPerspective.state = (boxContentsPerspective.state === "open") ? "close" : "open"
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
                            spacing: 2*Screen.height*0.0074 //16
                            anchors{
                                verticalCenter: parent.verticalCenter
                                left: parent.left
                            }

                            Row{
                                spacing: Screen.width*0.00208 //4
                                Text {
                                    text: "MIN_OBJECT_X : "
                                    color: MyStyle.colorText
                                    anchors.verticalCenter: parent.verticalCenter
                                    font.pixelSize: Screen.width*0.00833 //16
                                    font.styleName: "Bold"
                                }

                                MyTextField{
                                    id:minObjectX
                                    validator: RegExpValidator { regExp: /^-?[0-9]\d*(\.\d+)?$/ }
                                    text: "1 "
                                    width: Screen.width*0.0333 //64
                                    height: Screen.height*0.0333 //36
                                }
                                Text {
                                    text: ","
                                    color: MyStyle.colorText
                                    anchors.verticalCenter: parent.verticalCenter
                                    font.pixelSize: Screen.width*0.00833 //16
                                    font.styleName: "Bold"
                                }
                                MyTextField{
                                    id:minObjectY
                                    validator: RegExpValidator { regExp: /^-?[0-9]\d*(\.\d+)?$/ }
                                    text: "1"
                                    width: Screen.width*0.0333 //64
                                    height: Screen.height*0.0333 //36
                                }
                                Text {
                                    text: " : MIN_OBJECT_Y"
                                    color: MyStyle.colorText
                                    anchors.verticalCenter: parent.verticalCenter
                                    font.pixelSize: Screen.width*0.00833 //16
                                    font.styleName: "Bold"
                                }
                            }
                            Row{
                                spacing: Screen.width*0.00208 //4
                                Text {
                                    text: "MAX_OBJECT_X : "
                                    color: MyStyle.colorText
                                    anchors.verticalCenter: parent.verticalCenter
                                    font.pixelSize: Screen.width*0.00833 //16
                                    font.styleName: "Bold"
                                }
                                MyTextField{
                                    id:maxObjectX
                                    validator: RegExpValidator { regExp: /[0-9]+/ }
                                    text: "1"
                                    width: Screen.width*0.0333 //64
                                    height: Screen.height*0.0333 //36
                                }

                                Text {
                                    text: ","
                                    color: MyStyle.colorText
                                    anchors.verticalCenter: parent.verticalCenter
                                    font.pixelSize: Screen.width*0.00833 //16
                                    font.styleName: "Bold"
                                }
                                MyTextField{
                                    id:maxObjectY
                                    validator: RegExpValidator { regExp: /[0-9]+/ }
                                    text: "1"
                                    width: Screen.width*0.0333 //64
                                    height: Screen.height*0.0333 //36
                                }
                                Text {
                                    text: " : MAX_OBJECT_Y"
                                    color: MyStyle.colorText
                                    anchors.verticalCenter: parent.verticalCenter
                                    font.pixelSize: Screen.width*0.00833 //16
                                    font.styleName: "Bold"
                                }
                            }
                            Row{
                                spacing: Screen.width*0.00208 //4
                                Text {
                                    text: "OBJECT_X : "
                                    color: MyStyle.colorText
                                    anchors.verticalCenter: parent.verticalCenter
                                    font.pixelSize: Screen.width*0.00833 //16
                                    font.styleName: "Bold"
                                }
                                MyTextField{
                                    id:objectX
                                    validator: RegExpValidator { regExp: /[0-9]+/ }
                                    text: "1"
                                    width: Screen.width*0.0333 //64
                                    height: Screen.height*0.0333 //36
                                }

                                Text {
                                    text: ","
                                    color: MyStyle.colorText
                                    anchors.verticalCenter: parent.verticalCenter
                                    font.pixelSize: Screen.width*0.00833 //16
                                    font.styleName: "Bold"
                                }
                                MyTextField{
                                    id:objectY
                                    validator: RegExpValidator { regExp: /[0-9]+/ }
                                    text: "1"
                                    width: Screen.width*0.0333 //64
                                    height: Screen.height*0.0333 //36
                                }
                                Text {
                                    text: " : OBJECT_Y"
                                    color: MyStyle.colorText
                                    anchors.verticalCenter: parent.verticalCenter
                                    font.pixelSize: Screen.width*0.00833 //16
                                    font.styleName: "Bold"
                                }
                            }
                        }
                    }
                }
                states: [
                    State {
                        name: "open"
                        PropertyChanges { target: iconAccordion; rotation: 180 }
                        PropertyChanges { target: boxContentsPerspective; opacity: 1  }
                        PropertyChanges { target: boxContentsPerspective; visible: true  }
                    },
                    State {
                        name: "close"
                        PropertyChanges { target: iconAccordion; rotation: 0 }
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
                                target: iconAccordion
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
                                target: iconAccordion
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

        Rectangle{
            width : parent.width
            height : Screen.width*0.00833 //16
            color: "transparent"
        }

        MyButton{
            widthButton : parent.width
            heightButton : Screen.height*0.027
            textButton : "بازیابی"
            onBtnClicked: {
                boxDetail.load_location_calibration()
//                boxDetail.get_location_calibration()
            }
        }

        MyButton{
            widthButton : parent.width
            heightButton : Screen.height*0.027
            textButton : "ذخیره"
            onBtnClicked: {
                let result=DatabaseHandler.updateLocationcoefCalibration(minObjectX.text , minObjectY.text , maxObjectX.text , maxObjectY.text , objectX.text , objectY.text,0,0,0,0);
                if(result===-1)
                    ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۴۶)")
                else ArmanClass.notify("Success", "تغییرات ذخیره شد.")
            }
        }

        Rectangle{
            width: Screen.width*0.10416 //200//parent.width;
            height: Screen.height*0.2185 //236
            anchors.horizontalCenter:  parent.horizontalCenter

            color: "transparent"
            Desk {
                property int mycurrentFrameNumber: 0
                id:desk
                width: parent.width//*(1.8)//350
                height: parent.height//*(1.8)//186.6
                anchors.centerIn: parent
                //                anchors.fill: parent
                imagesource: "image://VisibleImageProvider/table/" + desk.mycurrentFrameNumber

                Connections {
                    target: CCUHandler
                    function onSignalUpdateObjectMoveX(x) {
                        // get maxmimum and minimum lenght of x
                        let maxObjectX = CCUHandler.getMaxObjectX()
                        let minObjectX = CCUHandler.getMinObjectX()

                        let deskX = desk.width - ((x - minObjectX) * desk.width / maxObjectX) - desk.rectangleWidth
                        desk.movetargetX(deskX)
                    }

                    function onSignalUpdateObjectMoveY(y) {
                        // get maxmimum and minimum lenght of y
                        let maxObjectY = CCUHandler.getMaxObjectY()
                        let minObjectY = CCUHandler.getMinObjectY()

                        let deskY = (y - minObjectY) * desk.height / maxObjectY //+ desk.rectangleWidth/2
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

                        // get maxmimum lenght of x and y
                        let maxObjectX = CCUHandler.getMaxObjectX()
                        let maxObjectY = CCUHandler.getMaxObjectY()

                        let minObjectX = CCUHandler.getMinObjectX()
                        let minObjectY = CCUHandler.getMinObjectY()

                        // calculate x and y based on table size
                        // let newX = parseInt((desk.width - (x + desk.rectangleWidth)) * maxObjectX / desk.width) + minObjectX
                        // let newY = parseInt((y) * maxObjectY / desk.height) + minObjectY
                        let newX = parseInt((desk.width - (x)) * maxObjectX / desk.width) + minObjectX
                        let newY = parseInt((y) * maxObjectY / desk.height) + minObjectY

                        console.error("NNNNEWWWWW width:", desk.width)
                        console.error("NNNNEWWWWW height:", desk.height)
                        console.error("NNNNEWWWWW maxObjectX:", maxObjectX)
                        console.error("NNNNEWWWWW maxObjectY:", maxObjectY)
                        console.error("NNNNEWWWWW minObjectX:", minObjectX)
                        console.error("NNNNEWWWWW minObjectY:", minObjectY)
                        console.error("NNNNEWWWWW X:", x)
                        console.error("NNNNEWWWWW Y:", y)
                        console.error("NNNNEWWWWW newX:", newX)
                        console.error("NNNNEWWWWW newY:", newY)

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
    }
}


