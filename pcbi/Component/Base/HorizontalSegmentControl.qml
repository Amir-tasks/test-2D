import QtQuick 2.9
import "qrc:/"
import "qrc:/Component/Base"
import QtQuick.Window 2.3

Item {
    id: item
    width: idSegmentControlContent.width
    height: Screen.height*0.04444 //48

    property var text: new Array
    property var iconSource: new Array
    property var value: new Array
    property int cellWidth: Screen.width*0.03125 //60
    property int fontSize: Screen.width*0.008854  //17
    property int iconSize: Screen.width*0.0125 //24
    property int radius: Screen.width*0.00625 //12
    property bool rtlDirection: true
    property color borderColor: MyStyle.colorPrimary
    signal clicked()

    property var isenabled
//    property var isenabled:[1,0,1,1,1]
    function changeValue(index){
        let values = new Array
        for(let i=0; i<10; i++){
            values[i] = 0
        }
        values[index]=1
        item.value=values
    }

//    Component.onCompleted: {
//        changeValue(index)
//        console.log("*** : "+access)
//        console.log("*** : "+isenabled)
//    }

    Rectangle{
        id: idSegmentControlContent
        width: idRowSegmentControlContent.width
        height: parent.height
        color: "transparent"
        border.width: Screen.width*0.001041 //2
        border.color: borderColor
        radius: item.radius
        Row{
            id: idRowSegmentControlContent
            height: parent.height
            spacing: Screen.width*0.00208 //4
            padding: Screen.width*0.00208 //4
            Repeater {
                id: idcount
                model: (item.text.length > item.iconSource.length) ? item.text.length : item.iconSource.length
                Rectangle{
                    width: item.cellWidth
                    height: parent.height-2*idRowSegmentControlContent.padding
                    color: "transparent"
                    enabled:isenabled[index]
                    Row{
                        height: parent.height
                        spacing: Screen.width*0.00208 //4
                        anchors.horizontalCenter: parent.horizontalCenter
                        layoutDirection: (item.rtlDirection) ? Qt.RightToLeft : Qt.LeftToRight
                        MyIcon {
                            id: idIcon
                            visible: (item.iconSource[index] === undefined) ? false : true
                            sizeIcon: item.iconSize
                            sourceIcon: (item.iconSource[index] === undefined) ? "" : item.iconSource[index]
                            colorIcon: MyStyle.colorText
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            id: idText
                            text: (item.text[index] === undefined) ? "" : item.text[index]
                            color: (isenabled[index])?MyStyle.colorText:"gray"
                            font.pixelSize: fontSize
                            font.styleName: "Medium"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    MouseArea{
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: {
                            if (value[index]===0){
                                idIcon.colorIcon=MyStyle.colorPrimary
                                idText.color=MyStyle.colorPrimary
                            }
                        }
                        onExited: {
                            if (value[index]===0){
                                idIcon.colorIcon=MyStyle.colorText
                                idText.color=MyStyle.colorText
                            }
                        }
                        onClicked: {
                            item.changeValue(index)
                            idIcon.colorIcon=MyStyle.colorText
                            idText.color=MyStyle.colorText
                            item.clicked()
                            //bgSegment.x= 4+index*(item.cellWidth)
                        }
                    }
                }
            }
        }
        Rectangle{
            id: bgSegment
            z: -1
            x: Screen.width*0.00208 //4
            y: Screen.height*0.0037 //4
            width: cellWidth
            height:  item.height - Screen.height*0.0074 //8
            color: MyStyle.colorPrimary
            radius: item.radius - Screen.width*0.00208 //4
            NumberAnimation on x { running: (item.value[0]); to: 4;}
            NumberAnimation on x { running: (item.value[1]); to: 4+(item.cellWidth+4)*1}
            NumberAnimation on x { running: (item.value[2]); to: 4+(item.cellWidth+4)*2}
            NumberAnimation on x { running: (item.value[3]); to: 4+(item.cellWidth+4)*3}
            NumberAnimation on x { running: (item.value[4]); to: 4+(item.cellWidth+4)*4}
//            NumberAnimation on x { running: (item.value[5]); to: 4+(item.cellWidth+4)*5}
//            NumberAnimation on x { running: (item.value[6]); to: 4+(item.cellWidth+4)*6}
        }
    }


}
