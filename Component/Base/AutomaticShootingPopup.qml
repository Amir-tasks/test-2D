import QtQuick 2.9
import QtQuick.Controls 2.5
import QtQuick.Window 2.3
import "qrc:/"

Popup {
    id: popupAlert
    modal: true
    focus: true
    closePolicy: Popup.NoAutoClose

    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }

    signal startCapturing(int offsetX, int offsetY, int objectWidth, int objectHeight)
    property var aspoints : new Array

    width: Screen.width/5 - Screen.width*0.00729 //14
    height: Screen.height/3

    function getAutomaticShotingcoefCalibration() {
        model.clear()
        var points= DatabaseHandler.getAutomaticShotingcoefCalibration()
        if(points===-1){
            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۹۳)")
            return;
        }
        for (var i = 0 ; i < points.length ; i++) {
            var aspoint = JSON.parse(points[i])
            aspoints.push(aspoint)
            model.insert(i ,{"key": aspoint.regionName})
        }
    }

    function setValue() {
        for (var i = 0 ; i < aspoints.length ; i++ ) {
            if (aspoints[i].regionName === comboboxCustomer.currentText) {
                p1x.text = aspoints[i].x1
                p1y.text = aspoints[i].y1
                p2x.text = aspoints[i].x2
                p2y.text = aspoints[i].y2
                p3x.text = aspoints[i].x3
                p3y.text = aspoints[i].y3
                p4x.text = aspoints[i].x4
                p4y.text = aspoints[i].y4
                regionName.text = aspoints[i].regionName
            }
        }
    }

    function regionNameIsIn(regionname) {
        for (var i = 0 ; i < aspoints.length ; i++ ) {
            if (aspoints[i].regionName === regionname) {
                return true
            }
        }
        return false
    }

    function clear() {
        p1x.text = ""
        p1y.text = ""
        p2x.text = ""
        p2y.text = ""
        p3x.text = ""
        p3y.text = ""
        p4x.text = ""
        p4y.text = ""
        regionName.text = ""
    }

    Component.onCompleted: {
        getAutomaticShotingcoefCalibration()
    }


    Column{
        anchors.fill: parent
        spacing: Screen.height*0.0074 //8
        Rectangle{
            id: bgTop
            width: parent.width
            height: Screen.height*0.0333 //36
            color: "transparent"
            Row{
                anchors.right: parent.right
                spacing: parent.width*0.1
                Text {
                    anchors{
                        verticalCenter: parent.verticalCenter
                    }
                    text: "عکسبرداری خودکار"
                    font.pointSize: Screen.width*0.00729 //14
                    color: MyStyle.colorText
                }
                MyButton{
                    id :bgBack
                    widthButton: parent.width*0.15
                    heightButton: parent.height
                    sourceIcon : "qrc:/icons/back.svg"
                    anchors.verticalCenter: parent.verticalCenter
                    onBtnClicked: function() {
                        GCUHandler.stop()
                        RealtimeImageProvider.stopCamera()
                        CCUHandler.stopAutoCapture()
                        CCUHandler.homing()
                        popupAlert.close()
                    }
                }
            }
        }
        Rectangle{//Divider
            width: parent.width
            height: 1 + Screen.height*0.000925 //1
            color: MyStyle.colorPrimaryLight
            opacity: 0.2
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Rectangle{
            width: parent.width
            height: Screen.height*0.05925 //64
            color: "transparent"
            Row{
                width: parent.width
                height: parent.height
                spacing: Screen.width*0.0052 //10
                Rectangle {
                    color: "transparent"
                    height: Screen.height*0.0444
                    width: parent.width - 3*Screen.height*0.0444 - Screen.width*0.01041 //20
                    MyComboBox{
                        id: comboboxCustomer
                        height: parent.height
                        width: parent.width
                        anchors{
                            verticalCenter: parent.verticalCenter
                            left: parent.left
                        }
                        font.pointSize: Screen.width*0.00625 //12
                        textRole: "key"

                        model : ListModel{
                            id : model
                        }
                        onActivated: {
                            setValue()
                        }
                    }
                }
                Rectangle {
                    color: "transparent"
                    width: Screen.height*0.0444
                    height: Screen.height*0.0444
                    MyButton {
                        sourceIcon : "qrc:/icons/plus-circle.svg"
                        widthButton : parent.width
                        heightButton : parent.height
                        anchors{
                            verticalCenter: parent.verticalCenter
                        }
                        onBtnClicked: function() {
                            if (regionName.text !== "" && p1x.text !== "" && p1y.text !== "" && p2x.text !== "" && p2y.text !== "" && p3x.text !== "" && p3y.text !== "" && p4x.text !== "" && p4y.text !== "") {
                                if (!regionNameIsIn(regionName.text)) {
                                    let result = DatabaseHandler.insertAutomaticShotingcoefCalibration(115,130,200,200,30,parseInt(p1x.text),parseInt(p1y.text),parseInt(p2x.text),
                                                                                                       parseInt(p2y.text),parseInt(p3x.text),parseInt(p3y.text),parseInt(p4x.text),parseInt(p4y.text) , regionName.text)
                                    if(result===-1)
                                        ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۱)")
                                } else {
                                    ArmanClass.notify("Error", "نام انتخاب شده برای ناحیه تکراری است.")
                                    return
                                }
                                model.clear()
                                getAutomaticShotingcoefCalibration()
                                ArmanClass.notify("Info", "پروفایل تصویر برداری افزوده شد.")
                            } else {
                                ArmanClass.notify("Warning", "ابتدا تمامی فیلد هارا به درستی پر کنید.")
                            }
                        }
                    }
                }

                Rectangle {
                    color: "transparent"
                    width: Screen.height*0.0444
                    height: Screen.height*0.0444
                    MyButton {
                        sourceIcon : "qrc:/icons/error-circle.svg"
                        widthButton : parent.width
                        heightButton : parent.height
                        bgColorButton : MyStyle.colorErorr
                        hoverColorBgButton : MyStyle.colorErorr
                        anchors{
                            verticalCenter: parent.verticalCenter
                        }
                        onBtnClicked: function() {
                            if (regionName.text !== "" && p1x.text !== "" && p1y.text !== "" && p2x.text !== "" && p2y.text !== "" && p3x.text !== "" && p3y.text !== "" && p4x.text !== "" && p4y.text !== "") {
                                let result = DatabaseHandler.delelteAutomaticShotingcoefCalibration(comboboxCustomer.currentValue)
                                if(result===-1) {
                                    ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۱)")
                                    return
                                }
                                ArmanClass.notify("Info", "پروفایل تصویر برداری خودکار انتخاب شده حذف شد.")
                                getAutomaticShotingcoefCalibration()
                                clear()
                            } else {
                                ArmanClass.notify("Warning", "ابتدا یک فیلد را برای حذف انتخاب کنید.")
                            }
                        }
                    }
                }

                Rectangle {
                    color: "transparent"
                    width: Screen.height*0.0444
                    height: Screen.height*0.0444
                    MyButton {
                        sourceIcon : "qrc:/icons/restart.svg"
                        widthButton : parent.width
                        heightButton : parent.height
                        anchors{
                            verticalCenter: parent.verticalCenter
                        }
                        onBtnClicked: function() {
                            clear()
                        }
                    }
                }
            }
        }

        Rectangle{//Divider
            width: parent.width
            height: 1 + Screen.height*0.000925 //1
            color: MyStyle.colorPrimaryLight
            opacity: 0.2
            anchors.horizontalCenter: parent.horizontalCenter
        }


        Column{
            width: parent.width
            spacing: Screen.height*0.0074 //8
            Row{
                spacing: Screen.width*0.00833 //16
                Row{
                    spacing: Screen.width*0.00208 //4
                    MyTextField{
                        id: p1x
                        width: Screen.width*0.04166 /*80*/
                        height: Screen.height*0.0333 //36
                        anchors.verticalCenter: parent.verticalCenter
                        validator: RegExpValidator { regExp: /[0-9A-F]+/ }
                        text: "540"
                        onTextEdited:{
                            CCUHandler.setPoints(p1x.text,p1y.text,p2x.text,p2y.text,p3x.text,p3y.text,p4x.text,p4y.text)
                        }
                    }
                    MyTextField{
                        id: p1y
                        width: Screen.width*0.04166 /*80*/
                        height: Screen.height*0.0333 //36
                        anchors.verticalCenter: parent.verticalCenter
                        validator: RegExpValidator { regExp: /[0-9A-F]+/ }
                        text: "1480"
                        onTextEdited:{
                            CCUHandler.setPoints(p1x.text,p1y.text,p2x.text,p2y.text,p3x.text,p3y.text,p4x.text,p4y.text)
                        }
                    }
                }
                Row{
                    spacing: Screen.width*0.00208 //4
                    MyTextField{
                        id: p2x
                        width: Screen.width*0.04166 /*80*/
                        height: Screen.height*0.0333 //36
                        anchors.verticalCenter: parent.verticalCenter
                        validator: RegExpValidator { regExp: /[0-9A-F]+/ }
                        text: "480"
                        onTextEdited:{
                            CCUHandler.setPoints(p1x.text,p1y.text,p2x.text,p2y.text,p3x.text,p3y.text,p4x.text,p4y.text)
                        }
                    }
                    MyTextField{
                        id: p2y
                        width: Screen.width*0.04166 /*80*/
                        height: Screen.height*0.0333 //36
                        anchors.verticalCenter: parent.verticalCenter
                        validator: RegExpValidator { regExp: /[0-9A-F]+/ }
                        text: "1450"
                        onTextEdited:{
                            CCUHandler.setPoints(p1x.text,p1y.text,p2x.text,p2y.text,p3x.text,p3y.text,p4x.text,p4y.text)
                        }
                    }
                }
            }
            Row{
                spacing: Screen.width*0.00833 //16
                Row{
                    spacing: Screen.width*0.00208 //4
                    MyTextField{
                        id: p3x
                        width: Screen.width*0.04166 /*80*/
                        height: Screen.height*0.0333 //36
                        anchors.verticalCenter: parent.verticalCenter
                        validator: RegExpValidator { regExp: /[0-9A-F]+/ }
                        text: "1480"
                        onTextEdited:{
                            CCUHandler.setPoints(p1x.text,p1y.text,p2x.text,p2y.text,p3x.text,p3y.text,p4x.text,p4y.text)
                        }
                    }
                    MyTextField{
                        id: p3y
                        width: Screen.width*0.04166 /*80*/
                        height: Screen.height*0.0333 //36
                        anchors.verticalCenter: parent.verticalCenter
                        validator: RegExpValidator { regExp: /[0-9A-F]+/ }
                        text: "540"
                        onTextEdited:{
                            CCUHandler.setPoints(p1x.text,p1y.text,p2x.text,p2y.text,p3x.text,p3y.text,p4x.text,p4y.text)
                        }
                    }
                }
                Row{
                    spacing: Screen.width*0.00208 //4
                    MyTextField{
                        id: p4x
                        width: Screen.width*0.04166 /*80*/
                        height: Screen.height*0.0333 //36
                        anchors.verticalCenter: parent.verticalCenter
                        validator: RegExpValidator { regExp: /[0-9A-F]+/ }
                        text: "1480"
                        onTextEdited:{
                            CCUHandler.setPoints(p1x.text,p1y.text,p2x.text,p2y.text,p3x.text,p3y.text,p4x.text,p4y.text)
                        }
                    }
                    MyTextField{
                        id: p4y
                        width: Screen.width*0.04166 /*80*/
                        height:Screen.height*0.0333 //36
                        anchors.verticalCenter: parent.verticalCenter
                        validator: RegExpValidator { regExp: /[0-9A-F]+/ }
                        text: "1480"
                        onTextEdited:{
                            CCUHandler.setPoints(p1x.text,p1y.text,p2x.text,p2y.text,p3x.text,p3y.text,p4x.text,p4y.text)
                        }
                    }
                }
            }

            Rectangle{//Divider
                width: parent.width
                height: 1 + Screen.height*0.000925 //1
                color: MyStyle.colorPrimaryLight
                opacity: 0.2
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Row{
                spacing: Screen.width*0.00833 //16
                MyTextField{
                    id: regionName
                    width:2*Screen.width*0.04166 /*160*/
                    height: Screen.height*0.0333 //36
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Defualt"
                }

                Label{
                    text: "نام ناحیه"
                    width: 2*Screen.width*0.04166 /*160*/
                    height: Screen.height*0.0333 //36
                    color: MyStyle.colorText
                    font.styleName: "Medium"
                    font.pointSize: Screen.width*0.00625 //12
                }
            }

            Rectangle{//Divider
                width: parent.width
                height: 1 + Screen.height*0.000925 //1
                color: MyStyle.colorPrimaryLight
                opacity: 0.2
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Rectangle{
                height: Screen.height*0.05925 //64
                width: parent.width
                color: "transparent"
                anchors.right: parent.right

                MyButton {
                    textButton: "شروع عکسبرداری"
                    widthButton : parent.width
                    heightButton : 5*Screen.height*0.0074 //8 parent.height-Screen.height*0.01481 //16
                    anchors{
                        bottom: parent.bottom
                        bottomMargin: 3*Screen.height*0.0074 //8
                    }
                    fontPointSize: Screen.width*0.00729 //14
                    onBtnClicked: function() {
                        if(CCUHandler.isInitiallizeDone()){
                            if (regionName.text !== "" && p1x.text !== "" && p1y.text !== "" && p2x.text !== "" && p2y.text !== "" && p3x.text !== "" && p3y.text !== "" && p4x.text !== "" && p4y.text !== "") {
                                CCUHandler.setPoints(p1x.text,p1y.text,p2x.text,p2y.text,p3x.text,p3y.text,p4x.text,p4y.text)
                                startCapturing(0,0,0,0)
                                return
                            } else {
                                ArmanClass.notify("Warning", "ابتدا یک پروفایل برای تصویر برداری انتخاب کنید .")
                            }
                        }
                        else{
                            ArmanClass.notify("Info", "در حال آماده سازی سامانه های حرکتی جهت عکسبرداری خودکار")
                        }
                    }
                }
            }
        }
    }
}
