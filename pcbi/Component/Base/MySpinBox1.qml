import QtQuick 2.0
import QtCharts 2.3
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtQuick.Window 2.15
import QtQuick.Controls.Universal 2.3
import QtQuick.Controls.Styles 1.4
import QtQuick.Controls.Material 2.3
import "qrc:/MaterialDesign.js" as MD
import "qrc:/"

Item {

    FontLoader {id: iconFont; source: "qrc:/Font/MaterialIcons-Regular.ttf"}

    property int widthBtns : (Screen.width)*0.019
    property int heightBtns: (Screen.width)*0.019
    property int widthInput: (Screen.width)*0.038
    property int heightInput: (Screen.width)*0.019
    property real inputValue: 1
    property real upperlimit: 1000
    property real lowerlimit: -1000
    property real step: 1
    property string unit
    property string fixedInputValue
    property bool enableFixed: false

    width: 4*widthBtns+8 ; height: heightBtns+16

    Rectangle{
        //anchors.left: leftSide
        id: bgSpinBox
        width: 4*widthBtns+8 ; height: heightBtns+16
        color: "transparent"

        MyButton{
            id: decreaseBtn
            widthButton: widthBtns
            heightButton: heightBtns
            textButton: MD.icons.arrow_drop_down
            fontFamily: iconFont.name
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            onBtnClicked: {
                if(lowerlimit < inputValue){
                    inputValue = inputValue-(1*step)
                }
            }
            fontPointSize :24
        }

//        TextField {
//            id: textfieldStepper
//            width:widthInput; height: heightInput
//            anchors.left: decreaseBtn.right; anchors.leftMargin: 4
//            anchors.verticalCenter: parent.verticalCenter
//            text: if(enableFixed == false){ inputValue + unit }
//                  else if (enableFixed == true){ fixedInputValue }
//            horizontalAlignment: TextInput.AlignHCenter
//            activeFocusOnPress : false

//        }

        MyTextField{
            id: textfieldStepper
            width:widthInput; height: heightInput
            anchors.left: decreaseBtn.right; anchors.leftMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            text: if(enableFixed == false){ inputValue + unit }
                  else if (enableFixed == true){ fixedInputValue }
            horizontalAlignment: TextInput.AlignHCenter
            activeFocusOnPress : false
            readOnly: true
            font.pointSize: 10
        }

        MyButton{

    }

}
