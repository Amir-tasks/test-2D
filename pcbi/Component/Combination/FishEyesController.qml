import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.11
import QtQuick.Layouts 1.3
import "qrc:/"
import "qrc:/Component/Base"

Rectangle {
    id: fishEyesController

    property int marginBox: Screen.width*0.00833//16
    property int heightBox: Screen.height*0.025 + Screen.height*0.01481 //16
    property int heightButton: Screen.height*0.032 + Screen.height*0.01481 //16
    property bool doorOpen: false // true
    property bool calibrationMode: false //
    property bool calibrationPage: false
    property int projectId
    property int  numberOfVisibleImageCaptured: 0


    width: Screen.height*0.46 ; height: (Screen.height)
    color: MyStyle.colorBackground
    anchors.leftMargin : Screen.width*0.004166 //8
    anchors.topMargin: Screen.height*0.0074 //8
    radius: Screen.width*0.00208 //4
    clip: true

    Connections {
        target: CCUHandler
        onSignalInitiallizeDone: {
            ArmanClass.notify("success", "سامانه های حرکتی آماده می باشند")
        }
    }

    Connections {
        target: VisibleImageProvider
        onSignalVisibleImageStored: {
            numberOfVisibleImageCaptured += 1
        }
        onSignalVisibleImageNotStored: {
            ArmanClass.notify("Error", "عملیات عکسبرداری مريی با خطا مواجه شده است")
        }
    }

    Connections {
        target: ImageProcessingProvider
        onSignalFaltRemoveFishEyesDistortion: {
            ArmanClass.notify("Error", "ابعاد صفحه نباید خالی یا مقداری کمتر از ۳ باشند.")
        }
        onSignalDoneRemoveFishEyesDistortion: function(fx , c1r2 , cx , c2r1 , fy , cy , c3r1 , c3r2 , c3r3 , k1 , k2 , k3 , p1) {
            RealtimeImageProvider.setMTX(fx , c1r2 , cx , c2r1 , fy , cy , c3r1 , c3r2 , c3r3 )
            RealtimeImageProvider.setK(k1 , k2 , k3 , p1)
            ArmanClass.notify("Success", "اثر فیش آیز حذف شد.")
        }

        function onRuntimeError (type,message){
          ArmanClass.notify(type, message)
    }

    }

    Component.onCompleted: {
        // get latest state ccu
        let objectX = CCUHandler.getObjectX()
        let objectY = CCUHandler.getObjectY()

        spinBoxMoveObject.inputValue1 =objectX
        spinBoxMoveObject.inputValue2 = objectY
        CCUHandler.homing()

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
                        MyButton{
                            id: btnSupreateFishEyesEffect
                            widthButton : parent.width/1.75
                            heightButton : parent.height
                            disableButton : (numberOfVisibleImageCaptured < 25 ) ? true : false
                            bgColorButton : (disableButton === true) ? "gray" : MyStyle.colorPrimary
                            textButton : "حذف اثر فیش آیز"
                            fontPointSize : Screen.width*0.006729 //11
                            onBtnClicked :{
                                ImageProcessingProvider.setBlackSquersAxisX(blackSquersX.text)
                                ImageProcessingProvider.setBlackSquersAxisY(blackSquersY.text)
                                ImageProcessingProvider.removeFishEyesDistortion()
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
                                sourceIcon: (numberOfVisibleImageCaptured === 0) ? "qrc:/icons/alert-circle.svg" : "qrc:/icons/check-circle.svg"
                                anchors.verticalCenter: parent.verticalCenter
                                colorIcon: (numberOfVisibleImageCaptured === 0) ? MyStyle.colorErorrLight : MyStyle.colorSuccess
                            }
                            Text {
                                text: (numberOfVisibleImageCaptured !== 0) ? "تعداد تصویر گرفته شده : "+ numberOfVisibleImageCaptured : "هنوز تصویری گرفته نشده"
                                anchors.verticalCenter: parent.verticalCenter
                                color: (numberOfVisibleImageCaptured === 0) ? MyStyle.colorErorrLight : MyStyle.colorSuccess
                                font.styleName: "Medium"
                                font.pointSize: Screen.width*0.0045 //12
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
                            text: "برای حذف اثر فیش آیز حداقل میبایست تعداد ۲۵ تصویر \nاز زوایای مختلف گرفته شود."
                            anchors.verticalCenter: parent.verticalCenter
                            color: MyStyle.colorWarning
                            font.styleName: "Medium"
                            font.pointSize: Screen.width*0.0053 //10
                        }
                    }
                }

                Rectangle{
                    width: parent.width ; height: heightBox
                    color: "transparent"
                    Row{
                        anchors.fill: parent
                        spacing: Screen.width*0.00625 //12
                        MyTextField{
                            id: blackSquersX
                            validator: RegExpValidator { regExp: /[0-9]+/ }
                            text: ""
                            width: Screen.width*0.025 //48
                            height: Screen.height*0.0333 //36
                        }
                        Text {
                            text: "ابعادصفحه درراستا X  "
                            anchors.verticalCenter: parent.verticalCenter
                            color: MyStyle.colorWarning
                            font.styleName: "Medium"
                            font.pointSize: Screen.width*0.0055
                        }

                        Rectangle{//Divider
                            width: Screen.width*0.00052 + 1
                            height: parent.height
                            color: MyStyle.colorPrimaryLight
                            opacity: 0.2
                        }
                        MyTextField{
                            id: blackSquersY
                            validator: RegExpValidator { regExp: /[0-9]+/ }
                            text: ""
                            width: Screen.width*0.025 //48
                            height: Screen.height*0.0333 //36
                        }
                        Text {
                            text: "ابعادصفحه درراستا Y  "
                            anchors.verticalCenter: parent.verticalCenter
                            color: MyStyle.colorWarning
                            font.styleName: "Medium"
                            font.pointSize: Screen.width*0.0055
                        }
                    }
                }

                Rectangle{
                    width: parent.width ; height: heightBox
                    color: "transparent"
                    Rectangle{
                        id: bgTakingPictures1
                        width: parent.width; height: parent.height
                        color: "transparent"
                        MyButton{
                            widthButton : parent.width - Screen.width*0.004166 //8
                            heightButton : parent.height
                            textButton : "عکسبرداری"
                            sourceIcon: "qrc:/icons/camera.svg"
                            anchors.right: parent.right;
                            anchors.verticalCenter: parent.verticalCenter
                            fontPointSize : Screen.width*0.00625 //12
                            onBtnClicked :{
                                let fileNmae = VisibleImageProvider.captureVisiable(0,true)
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

            Row{
                width: parent.width
                height: heightBox

                Text {
                    id: txtTitle4
                    text: "جابجایی"
                    color : MyStyle.colorText
                    anchors.right: parent.right
                    anchors.rightMargin: Screen.width*0.004166 //8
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

                                // rollback the input value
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
                            console.log("++++homing+++1")
                            CCUHandler.homing()
                            console.log("++++homing+++2")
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
        }
    }
}
