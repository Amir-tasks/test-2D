import QtQuick 2.15
import QtQuick.Controls 1.1
import QtQuick.Window 2.3
import "qrc:/"

Item
{
    id: item

    signal valuesChanged(int valueLowerLimit, real valuGamma , int valueUpperLimit);

    property int valueLowerLimit:  from
    property int valueUpperLimit:  to
    property int bitDepth: ArmanClass.getBitDepth()
    property int pointerValue: (bitDepth == 16) ?  32768 : 128
    property real valueGama : 1.0

    function rgbToGamma(rgb){
        let coef = (bitDepth === 16) ? 65535 : 255
        return ((10.128*Math.pow((Math.E),-0.01714*((rgb - item.valueLowerLimit)/(item.valueUpperLimit - item.valueLowerLimit))*coef))-0.128).toFixed(2)

    }

    function gammaToRGB(gamma){
        let coef = (bitDepth === 16) ? 65535 : 255
        return (((((Math.log((gamma+0.128)/10.128))/(Math.log(Math.E)))/-0.01714)/coef*(item.valueUpperLimit-item.valueLowerLimit))+item.valueLowerLimit).toFixed(2)
    }

    property int from
    property int to
    property int widthSlider : parent.width
    property bool live:        true

    property int  barSize: Screen.width*0.00208 //4
    property int  handleWidthSize: Screen.width*0.00625 //12
    property int  handleHeightSize: Screen.height*0.01851 //20
    property color backgroundColor: MyStyle.colorBackground1
    property color handleColor:     MyStyle.colorPrimary
    property color borderColor:     "white"
    property color selectColor:      MyStyle.colorPrimary

    Rectangle{
        width: parent.width
        height: item.barSize
        anchors{
            bottom: bar.top
            leftMargin: 0.5 * handleWidthSize
            rightMargin:0.5 * handleWidthSize
            left:   parent.left
            right:  parent.right
        }
        gradient: Gradient {
            orientation : Gradient.Horizontal
            GradientStop { position: 0.0; color: "black" }
            GradientStop { position: 1.0; color: "white" }
        }
    }

    Rectangle{
        id: bar

        width: parent.width
        height: item.barSize
        anchors.left:           parent.left
        anchors.right:          parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins:        0.5 * handleWidthSize
        color:        MyStyle.colorBackground1

        Rectangle
        {
            color: item.selectColor

            x:      parent.width * (item.valueLowerLimit - item.from) / (item.to - item.from)
            y:      0
            width:  parent.width * (item.valueUpperLimit - item.from) / (item.to - item.from) - x
            height: parent.height
        }
    }

    MyIcon {
        id: firstHandle
        sourceIcon: "qrc:/icons/cursorSlider.svg"
        width:  handleWidthSize
        height: handleHeightSize
        colorIcon: MyStyle.colorPrimary
        property int handlePos: firstHandleMA.drag.active ? 0 : ((item.valueLowerLimit - item.from) / (item.to - item.from)) * bar.width

        anchors{
            top: bar.bottom
        }

        x:  handlePos

        MouseArea
        {
            id: firstHandleMA

            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            drag.target:   firstHandle
            drag.minimumX: 0
            drag.maximumX: pointerHandle.handlePos - (bar.width / item.to - item.from)
            drag.minimumY: 0
            drag.maximumY: 0

            onReleased:
            {
                item.promoteValues();
                firstHandle.z=3
                pointerHandle.z=2
                secondHandle.z=1
            }
        }

        onXChanged:
        {
            if (firstHandleMA.drag.active)
            {
                item.valueLowerLimit = item.from + (x / bar.width) * (item.to - item.from);
                item.pointerValue = gammaToRGB(item.valueGama)
                if (item.live) item.promoteValues();
            }
        }
    }

    MyIcon {
        id: secondHandle
        sourceIcon: "qrc:/icons/cursorSlider.svg"
        width:  handleWidthSize
        height: handleHeightSize
        colorIcon: MyStyle.colorPrimary
        property int handlePos: secondHandleMA.drag.active ? 0 : ((item.valueUpperLimit - item.from) / (item.to - item.from)) * bar.width

        anchors{
            top: bar.bottom
        }

        x:      handlePos

        MouseArea
        {
            id: secondHandleMA

            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            drag.target:   secondHandle
            drag.minimumX: pointerHandle.handlePos + (bar.width / item.to - item.from)
            drag.maximumX: bar.width
            drag.minimumY: 0
            drag.maximumY: 0

            onReleased:
            {
                item.promoteValues();
                firstHandle.z=1
                pointerHandle.z=2
                secondHandle.z=3
            }
        }

        onXChanged:
        {
            if (secondHandleMA.drag.active)
            {
                //item.pointerValue = gammaToRGB(1.14)
                item.pointerValue = gammaToRGB(item.valueGama)
                //item.valueGama = rgbToGamma(item.pointerValue)
                item.valueUpperLimit = item.from + ((x) / bar.width) * (item.to - item.from);
                if (item.live) item.promoteValues();
            }
        }
    }

    MyIcon {
        sourceIcon: "qrc:/icons/cursorSlider.svg"
        width:  handleWidthSize
        height: handleHeightSize
        colorIcon: MyStyle.colorPrimary
        id: pointerHandle

        property int handlePos: pointerHandleMA.drag.active ? 0 : ((item.pointerValue - item.from) / (item.to - item.from)) * bar.width

        anchors{
            top: bar.bottom
        }

        x:      handlePos

        MouseArea
        {
            id: pointerHandleMA

            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            drag.target:   pointerHandle
            drag.minimumX: firstHandle.handlePos
            drag.maximumX: secondHandle.handlePos
            drag.minimumY: 0
            drag.maximumY: 0

            onReleased:
            {
                item.promoteValues();
                firstHandle.z=2
                pointerHandle.z=3
                secondHandle.z=1
            }
        }

        onXChanged:
        {
            if (pointerHandleMA.drag.active)
            {
                item.pointerValue = item.from + ((x) / bar.width) * (item.to - item.from);
                item.valueGama =  rgbToGamma(item.pointerValue)
                console.log("value gamma", item.valueGama)
                if (item.live) item.promoteValues();
            }
        }
    }

    function promoteValues()
    {
        item.valuesChanged(item.valueLowerLimit,item.valueGama, item.valueUpperLimit);
    }
}
