import QtQuick 2.15
import QtQuick.Controls 1.1
import QtQuick.Window 2.3
import "qrc:/"

Item
{
    id: item

    signal valuesChanged(int pointerValue);

    property int pointerValue: (to-from)/2+from
    property int from
    property int to
    property int step : 1
    property int widthSlider : parent.width
    property bool live: false
    property int  handleWidthSize: Screen.width*0.00625 //12
    property int  barSize: Screen.height*0.0037 //4
    property int  handleSize: Screen.height*0.01851 //20
    property int  handleHeightSize: Screen.height*0.01851 //20
    property color backgroundColor: MyStyle.colorBackground1
    property color handleColor:     MyStyle.colorPrimary
    property color borderColor:     "white"
    property color selectColor:     MyStyle.colorPrimary

    implicitHeight: handleSize
    implicitWidth: widthSlider
    Rectangle{
        id: bar

        width: parent.width
        height: item.barSize
        anchors.left:           parent.left
        anchors.right:          parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins:        0.5 * handleWidthSize
        color:        "black"
        radius: Screen.width*0.00208 //4
        Rectangle
        {
            color: item.selectColor

            x:      0
            y:      0
            width:  parent.width * (item.pointerValue - item.from) / (item.to - item.from)
            height: parent.height
            radius: Screen.width*0.00208 //4
        }

        MouseArea
        {
            anchors.fill: parent

            onClicked:
            {
                if (from < mouse.x < to)
                {
                    item.pointerValue = item.from + (mouse.x / width) * (item.to - item.from)
                }
            }
        }
    }

    MyIcon {
        id: pointerHandle
        sourceIcon: "qrc:/icons/cursorSlider.svg"
        width:  handleWidthSize
        height: handleHeightSize
        colorIcon: MyStyle.colorPrimary
        property int handlePos: pointerHandleMA.drag.active ? 0 : Math.max(1,( bar.width/ (item.to - item.from)) * (item.pointerValue - item.from))
//        property int handlePos:  ((item.pointerValue - item.from) / (item.to - item.from)) * bar.width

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
            drag.minimumX: 0
            drag.maximumX: bar.width
            drag.minimumY: 0
            drag.maximumY: 0
            onReleased:
            {
                item.promoteValues();
            }
        }



        onXChanged:
        {

            if (pointerHandleMA.drag.active)
            {
                item.pointerValue = item.from + (x / bar.width) * (item.to - item.from);
                if (item.live) item.promoteValues();
            }
        }
    }

    function promoteValues()
    {
        item.valuesChanged(item.pointerValue);
    }
}
