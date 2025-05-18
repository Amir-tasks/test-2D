import QtQuick 2.0
import QtCharts 2.3
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtQuick.Window 2.15
import "qrc:/"

Item {
    id : item

    signal increase;
    signal decrease;
    signal edite
    property int widthBtns : Screen.width*0.01875 //36
    property int heightBtns: Screen.height*0.0333 //36
    property int heightInput: Screen.height*0.0333 //36
    property int widthSpinBox: 4*widthBtns
    property real inputValue: 10
    property real upperlimit: 1000
    property real lowerlimit: -1000
    property real step: 1
    property string unit : ""
    property string fixedInputValue
    property bool enableFixed: false
    property bool editable: false
    property bool rtlDirection: true


    property int previousValue: 0

    width: widthSpinBox ; height: heightBtns

    // if decrease signal invoked and any error occured, we can rollback the inputValue by calling this function
    function increaseFailed() {
        if(!ArmanClass.getDebugMode()) inputValue = previousValue
    }

    // if decrease signal invoked and any error occured, we can rollback the inputValue by calling this function
    function decreaseFailed() {
        if(!ArmanClass.getDebugMode()) inputValue = previousValue
    }

    Rectangle{
        //anchors.left: leftSide
        id: bgSpinBox
        width: widthSpinBox ; height: heightBtns
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
        border.width: Screen.width*0.00104 //2
        border.color: MyStyle.colorPrimary
        anchors.verticalCenter: parent.verticalCenter

        MySpinBoxButton{
            id: decreaseBtn
            widthButton: widthBtns
            heightButton: heightBtns
            sourceIcon: "qrc:/icons/down.svg"
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            onBtnClicked: {
                if(lowerlimit < inputValue < upperlimit){
                    if(inputValue === lowerlimit)
                    {
                        decreaseBtn.unclick = true
                        ArmanClass.notify("Warning", `حداکثر میزان پایین آوردن مقدار ${lowerlimit} می باشد`)
                        return
                    }

                    // calculate new value which we want to change and check it with lowerlimit
                    let newVal = inputValue-(1*step)
                    if(newVal < lowerlimit)
                    {
                        newVal = lowerlimit
                    }

                    // set the input value to newVal and invoke the decrease signal
                    previousValue = inputValue
                    inputValue = newVal
                    decrease()
                }
                fontPointSize :24
            }
        }
        Rectangle{
            id: textfieldStepper
            width:2*widthBtns; height: heightInput
            anchors.left: decreaseBtn.right; anchors.leftMargin: Screen.width*0.00208 //4
            color: "transparent"

            Label{
                visible: (editable) ? false : true
                text: if(enableFixed == false){ inputValue }
                      else if (enableFixed == true){ fixedInputValue +" : "+ inputValue}
                anchors{
                    verticalCenter: parent.verticalCenter
                    horizontalCenter: if(unit == "") parent.horizontalCenter
                    right: if(rtlDirection && unit !== "") parent.right
                    left: if(!rtlDirection && unit !== "") parent.left
                    rightMargin: if(rtlDirection && unit !== "") Screen.width*0.00416 //8
                    leftMargin: if(!rtlDirection && unit !== "") Screen.width*0.00416 //8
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
                    rightMargin: if(!rtlDirection) Screen.width*0.00416 //8
                    leftMargin: if(rtlDirection) Screen.width*0.00416 //8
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
                    rightMargin: if(!rtlDirection) Screen.width*0.00416 //8
                    leftMargin: if(rtlDirection) Screen.width*0.00416 //8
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
                id: valueTextfield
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
                text: if(enableFixed == false){ inputValue }
                      else if (enableFixed == true){ fixedInputValue +" : "+ inputValue}
                font.pointSize: Screen.width*0.00625 //12
                font.styleName: "Medium"
//                inputMethodHints: Qt.ImhDigitsOnly
                validator: RegExpValidator { regExp: /[0-9]+/ }
                onTextChanged: {
                    if (text > inputValue) {
                        if(text >= upperlimit)
                        {
                            increaseBtn.unclick = true
                            ArmanClass.notify("Warning", `حداکثر میزان بالابردن مقدار ${upperlimit} می باشد`)
                            inputValue = upperlimit
                            increase()
                            return
                        }
                        inputValue=text
                        increase()
                    } else if (text < inputValue) {
                        if(text <= lowerlimit)
                        {
                            decreaseBtn.unclick = true
                            ArmanClass.notify("Warning", `حداکثر میزان پایین آوردن مقدار ${lowerlimit} می باشد`)
                            inputValue = lowerlimit
                            decrease()
                            return
                        }
                        inputValue=text
                        decrease()
                    }
                }
            }
        }

        MySpinBoxButton{
            id: increaseBtn
            widthButton: widthBtns
            heightButton: heightBtns
            sourceIcon: "qrc:/icons/up.svg"
            anchors.right:parent.right;
            anchors.verticalCenter: parent.verticalCenter
            onBtnClicked: {

                if(inputValue === upperlimit)
                {
                    increaseBtn.unclick = true
                    ArmanClass.notify("Warning", `حداکثر میزان بالابردن مقدار ${upperlimit} می باشد`)
                    return
                }

                // calculate new value which we want to change and check it with upperlimit
                let newVal = inputValue + (1 * step)

                // if newVal is more than upperlimit, we set the upperlimit to newVal
                if(newVal > upperlimit)
                {
                    newVal = upperlimit
                }

                // set the input value to newVal and invoke the increase signal
                previousValue = inputValue
                inputValue = newVal
                increase()
            }
            fontPointSize : Screen.width*0.0125 //24
        }
    }
}
