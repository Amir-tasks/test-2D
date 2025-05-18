import QtQuick 2.9
import QtCharts 2.3
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtQuick.Window 2.15
import "qrc:/"

Item {
    id : item
    signal increase(string fixedInput, int value);
    signal decrease(string fixedInput, int value);
    signal release(string fixedInput);
    signal pressAndHold(string fixedInput , bool dir);

    property bool visible1: true
    property bool visible2: true
    property int widthBtns : (Screen.width)*0.019
    property int heightBtns: (Screen.width)*0.019
    property int widthInput: (Screen.width)*0.038
    property int heightInput: (Screen.width)*0.019
    property real inputValue1: 10
    property real inputValue2: 10
    property real upperlimit1: 1000
    property real lowerlimit1: -1000
    property real upperlimit2: 1000
    property real lowerlimit2: -1000
    property real step: 1
    property string unit : ""
    property string fixedInputValue1
    property string fixedInputValue2
    property bool enableFixed: false
    property bool editable: false
    property bool rtlDirection: true
    property real previousValue1: 0
    property real previousValue2: 0

    // if increase signal invoked and any error occured, we can rollback the inputValue by calling this function
    function increase1Failed() {
        inputValue1 = previousValue1
    }

    function increase2Failed() {
        inputValue2 = previousValue2
    }

    // if decrease signal invoked and any error occured, we can rollback the inputValue by calling this function
    function decrease1Failed() {
        inputValue1 = previousValue1
    }

    function decrease2Failed() {
        inputValue2 = previousValue2
    }

    Row {
        width: parent.width
        height: heightBtns
        spacing: Screen.width*0.00208 //4
        layoutDirection: Qt.RightToLeft


        Rectangle {
            width: parent.width*2.5/6
            height: parent.height
            color: "transparent"
            visible: visible2
            Row {
                width: parent.width
                height: parent.height
                Rectangle {
                    width: parent.width/4
                    height: parent.height
                    color : "transparent"
                    MySpinBoxButton{
                        id: upBtn
                        widthButton: widthBtns
                        heightButton: heightBtns
                        sourceIcon: "qrc:/icons/up.svg"
                        anchors.right : parent.right
                        onBtnClicked: {
                            if(inputValue2 === upperlimit2)
                            {
                                ArmanClass.notify("Warning", `حداکثر میزان بالابردن مقدار ${upperlimit2} می باشد`)
                                return
                            }

                            // calculate new value which we want to change and check it with upperlimit2
                            let newVal = inputValue2+(step)
                            if(newVal > upperlimit2)
                            {
                                newVal = upperlimit2
                            }

                            // set the input value to newVal and invoke the increase signal
                            previousValue2 = inputValue2
                            inputValue2 = newVal
                            increase(fixedInputValue2, inputValue2)
                        }
                    }
                }
                Rectangle{
                    id: textfieldStepperY
                    width:parent.width/2
                    height: heightInput
                    color: MyStyle.colorBackground1
                    radius: Screen.width*0.00625 //12
                    border.width: Screen.width*0.00104 //2
                    border.color: MyStyle.colorPrimary

                    Label{
                        visible: (editable) ? false : true
                        text: if(enableFixed == false){ inputValue2 }
                              else if (enableFixed == true){ fixedInputValue2 +" : "+ inputValue2}
                        anchors{
                            verticalCenter: parent.verticalCenter
                            horizontalCenter: if(unit == "") parent.horizontalCenter
                            right: if(rtlDirection && unit !== "") parent.right
                            left: if(!rtlDirection && unit !== "") parent.left
                            rightMargin: if(rtlDirection && unit !== "") Screen.width*0.0041 //8
                            leftMargin: if(!rtlDirection && unit !== "") Screen.width*0.0041 //8
                        }
                        font.styleName: "Medium"
                        font.pointSize: Screen.width*0.0052 //10
                    }
                    Label{
                        visible: (editable) ? false : true
                        anchors{
                            verticalCenter: parent.verticalCenter
                            right: if(!rtlDirection) parent.right
                            left: if(rtlDirection) parent.left
                            rightMargin: if(!rtlDirection) Screen.width*0.0041 //8
                            leftMargin: if(rtlDirection) Screen.width*0.0041 //8
                        }
                        color: MyStyle.colorText
                        text: unit
                        font.pointSize: Screen.width*0.0052 //10
                        background : Rectangle{
                            color: "transparent"
                        }
                    }

                    Label{
                        visible: (editable) ? true : false
                        anchors{
                            verticalCenter: parent.verticalCenter
                            right: if(!rtlDirection) parent.right
                            left: if(rtlDirection) parent.left
                            rightMargin: if(!rtlDirection) Screen.width*0.0041 //8
                            leftMargin: if(rtlDirection) Screen.width*0.0041 //8
                        }
                        color: MyStyle.colorText
                        text: unit
                        font.pointSize: Screen.width*0.0052 //10
                        background : Rectangle{
                            color: "transparent"
                        }
                    }
                    MyTextField{
                        visible: (editable) ? true : false
                        id: valueTextfieldY
                        height: parent.height
                        anchors{
                            verticalCenter: parent.verticalCenter
                            horizontalCenter: if(unit == "") parent.horizontalCenter
                            right: if(rtlDirection && unit !== "") parent.right
                            left: if(!rtlDirection && unit !== "") parent.left
                            rightMargin: if(rtlDirection && unit !== "") 0
                            leftMargin: if(!rtlDirection && unit !== "") 0
                        }
                        background : Rectangle{
                            color: "transparent"
                        }
                        text: if(enableFixed == false){ inputValue2 }
                              else if (enableFixed == true){ fixedInputValue2 +" : "+ inputValue2}
                        font.pointSize: Screen.width*0.0052 //10
                        font.styleName: "Medium"
                        inputMethodHints: Qt.ImhDigitsOnly
                    }
                }


                Rectangle {
                    width: parent.width/4
                    height: parent.height
                    color : "transparent"
                    MySpinBoxButton{
                        id: downBtn
                        widthButton: widthBtns
                        heightButton: heightBtns
                        sourceIcon: "qrc:/icons/down.svg"
                        onBtnClicked: {
                            if(inputValue2 === lowerlimit2)
                            {
                                ArmanClass.notify("Warning", `حداکثر میزان پایین آوردن مقدار ${lowerlimit2} می باشد`)
                                return
                            }

                            // calculate new value which we want to change and check it with lowerlimit2
                            let newVal = inputValue2-(step)
                            if (newVal < lowerlimit2)
                            {
                                newVal = lowerlimit2
                            }

                            // set the input value to newVal and invoke the decrease signal
                            previousValue2 = inputValue2
                            inputValue2 = newVal
                            decrease(fixedInputValue2, inputValue2)
                        }
                    }
                }
            }
        }

        Rectangle {
            width: parent.width*2.5/6
            height: parent.height
            color: "transparent"
            visible: visible1
            Row {
                width: parent.width
                height: parent.height
                Rectangle {
                    width: parent.width/4
                    height: parent.height
                    color : "transparent"
                    MySpinBoxButton{
                        id: leftBtn
                        widthButton: widthBtns
                        heightButton: heightBtns
                        sourceIcon: "qrc:/icons/left.svg"
                        anchors.right : parent.right
                        onBtnClicked: {
                            if(inputValue1 === lowerlimit1)
                            {
                                ArmanClass.notify("Warning", `حداکثر میزان پایین آوردن مقدار ${lowerlimit1} می باشد`)
                                return
                            }

                            // calculate new value which we want to change and check it with lowerlimit1
                            let newVal = inputValue1-(step)
                            if (newVal < lowerlimit1)
                            {
                                newVal = lowerlimit1
                            }

                            // set the input value to newVal and invoke the decrease signal
                            previousValue1 = inputValue1
                            inputValue1 = newVal
                            decrease(fixedInputValue1, inputValue1)
                        }
                    }
                }

                Rectangle{
                    id: textfieldStepperX
                    width:parent.width/2
                    height: heightInput
                    color: MyStyle.colorBackground1
                    radius: Screen.width*0.00625 //12
                    border.width: Screen.width*0.00104 //2
                    border.color: MyStyle.colorPrimary
                    Label{
                        visible: (editable) ? false : true
                        text: if(enableFixed == false){ inputValue1 }
                              else if (enableFixed == true){ fixedInputValue1 +" : "+ inputValue1}
                        anchors{
                            verticalCenter: parent.verticalCenter
                            horizontalCenter: if(unit == "") parent.horizontalCenter
                            right: if(rtlDirection && unit !== "") parent.right
                            left: if(!rtlDirection && unit !== "") parent.left
                            rightMargin: if(rtlDirection && unit !== "") Screen.width*0.0041 //8
                            leftMargin: if(!rtlDirection && unit !== "") Screen.width*0.0041 //8
                        }
                        font.styleName: "Medium"
                        font.pointSize: Screen.width*0.0052 //10
                    }
                    Label{
                        visible: (editable) ? false : true
                        anchors{
                            verticalCenter: parent.verticalCenter
                            right: if(!rtlDirection) parent.right
                            left: if(rtlDirection) parent.left
                            rightMargin: if(!rtlDirection) Screen.width*0.0041 //8
                            leftMargin: if(rtlDirection) Screen.width*0.0041 //8
                        }
                        color: MyStyle.colorText
                        text: unit
                        font.pointSize: Screen.width*0.0052 //10
                        background : Rectangle{
                            color: "transparent"
                        }
                    }
                    Label{
                        visible: (editable) ? true : false
                        anchors{
                            verticalCenter: parent.verticalCenter
                            right: if(!rtlDirection) parent.right
                            left: if(rtlDirection) parent.left
                            rightMargin: if(!rtlDirection) Screen.width*0.0041 //8
                            leftMargin: if(rtlDirection) Screen.width*0.0041 //8
                        }
                        color: MyStyle.colorText
                        text: unit
                        font.pointSize: Screen.width*0.0052 //10
                        background : Rectangle{
                            color: "transparent"
                        }
                    }
                    MyTextField{
                        visible: (editable) ? true : false
                        id: valueTextfieldX
                        height: parent.height
                        anchors{
                            verticalCenter: parent.verticalCenter
                            horizontalCenter: if(unit == "") parent.horizontalCenter
                            right: if(rtlDirection && unit !== "") parent.right
                            left: if(!rtlDirection && unit !== "") parent.left
                            rightMargin: if(rtlDirection && unit !== "") 0
                            leftMargin: if(!rtlDirection && unit !== "") 0
                        }
                        background : Rectangle{
                            color: "transparent"
                        }
                        text: if(enableFixed == false){ inputValue1 }
                              else if (enableFixed == true){ fixedInputValue1 +" : "+ inputValue1}
                        font.pointSize: Screen.width*0.0052 //10
                        font.styleName: "Medium"
                        inputMethodHints: Qt.ImhDigitsOnly
                    }
                }

                Rectangle {
                    width: parent.width/4
                    height: parent.height
                    color : "transparent"
                    MySpinBoxButton{
                        id: rightBtn
                        widthButton: widthBtns
                        heightButton: heightBtns
                        sourceIcon: "qrc:/icons/right.svg"
                        anchors.left: parent.left
                        onBtnClicked: {
                            if(inputValue1 === upperlimit1)
                            {
                                ArmanClass.notify("Warning", `حداکثر میزان بالابردن مقدار ${upperlimit1} می باشد`)
                                return
                            }

                            // calculate new value which we want to change and check it with upperlimit1
                            let newVal = inputValue1+(step)
                            if(newVal > upperlimit1)
                            {
                                newVal = upperlimit1
                            }

                            // set the input value to newVal and invoke the increase signal
                            previousValue1 = inputValue1
                            inputValue1 = newVal
                            increase(fixedInputValue1, inputValue1)
                        }
                    }
                }
            }
        }

        Rectangle {
            width: parent.width/6
            height: parent.height
            color: "transparent"

            Row{
                layoutDirection: Qt.RightToLeft
                width: parent.width
                height: parent.height
                spacing: Screen.width*0.00208 //4
                MyTextField{
                    id:unitCustomer
                    width: parent.width-Screen.width*0.0125 //24
                    height: parent.height
                    font.pointSize: Screen.width*0.004166 //8
                    anchors.verticalCenter: parent.verticalCenter
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    placeholderText: "  گام"
                    onTextEdited:{
                    }
                }
                MyButton {
                    widthButton: Screen.width*0.0125 //24
                    heightButton: Screen.height*0.02222 //24
                    sourceIcon: "qrc:/icons/plus.svg"
                    anchors.verticalCenter: parent.verticalCenter
                    onBtnClicked: function() {
                        if (unitCustomer.text >= 10) {
                            step = unitCustomer.text
                        } else {
                            ArmanClass.notify("Error" , "واحد دلخواه باید بزرگتراز ۱۰ باشد")
                        }
                    }
                }
            }
        }
    }
}
