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

    property int widthBtns : (Screen.width)*0.016
    property int heightBtns: (Screen.width)*0.016
    property int widthInput: (Screen.width)*0.032
    property int heightInput: (Screen.width)*0.016
    property real inputValue1: 10
    property real upperlimit1: 1000
    property real lowerlimit1: -1000
    property real step: 1
    property string unit : ""
    property string fixedInputValue1
    property bool enableFixed: false
    property bool editable: false
    property bool rtlDirection: true
    property real previousValue1: 0

    // if increase signal invoked and any error occured, we can rollback the inputValue by calling this function
    function increase1Failed() {
        inputValue1 = previousValue1
    }


    // if decrease signal invoked and any error occured, we can rollback the inputValue by calling this function
    function decrease1Failed() {
        inputValue1 = previousValue1
    }


    Row{
        width: parent.width
        Column{
            width: parent.width/2
            spacing: 0
            Row{
                width: parent.width
                height: heightBtns
                MySpinBoxButton{
                    id: upBtn
                    widthButton: widthBtns
                    heightButton: heightBtns
                    sourceIcon: "qrc:/icons/up.svg"
                    anchors{
                        left: parent.left
                        leftMargin:  Screen.width*0.01875 //36
                    }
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
            Row{
                width: parent.width
                height: heightBtns/3

            }
            Row{
                width: parent.width
                height: heightBtns
                leftPadding: Screen.width*0.01875 //36
                MySpinBoxButton{
                    id: downBtn
                    widthButton: widthBtns
                    heightButton: heightBtns
                    sourceIcon: "qrc:/icons/down.svg"
                    anchors{
                        left: parent.left
                        leftMargin: Screen.width*0.01875 //36
                    }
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
        }
        Column{
            width: parent.width/2
            spacing: Screen.height*0.0111 //12
            topPadding: Screen.height*0.02777 //30
            bottomPadding: Screen.height*0.02777 //12

            Row{
                width: parent.width
                height: heightInput
                spacing: Screen.width*0.004166 //8
                Rectangle{
                    id: textfieldStepper
                    width:2*widthInput; height: heightInput
                    anchors.right: parent.right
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
                            rightMargin: if(rtlDirection && unit !== "") 8
                            leftMargin: if(!rtlDirection && unit !== "") 8
                        }
                        font.styleName: "Medium"
                        font.pointSize: Screen.width*0.00625 //12
                    }
                    Label{
                        visible: (editable) ? false : true
                        anchors{
                            verticalCenter: parent.verticalCenter
                            right: if(!rtlDirection) parent.right
                            left: if(rtlDirection) parent.left
                            rightMargin: if(!rtlDirection) Screen.width*0.004166 //8
                            leftMargin: if(rtlDirection) Screen.width*0.004166 //8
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
                            rightMargin: if(!rtlDirection) Screen.width*0.004166 //8
                            leftMargin: if(rtlDirection) Screen.width*0.004166 //8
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
                        text: if(enableFixed == false){ inputValue1 }
                              else if (enableFixed == true){ fixedInputValue1 +" : "+ inputValue1}
                        font.pointSize: Screen.width*0.00625 //12
                        font.styleName: "Medium"
                        inputMethodHints: Qt.ImhDigitsOnly
                    }
                }
            }
        }
    }
}
