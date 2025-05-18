import QtQuick 2.0
import "qrc:/"
import QtQuick.Window 2.3

Rectangle{

    width: widthSegmentControl
    height : heightSegmentControl
    border.width: Screen.width*0.00104 //2
    border.color: MyStyle.colorPrimary
    radius: Screen.width*0.00416 //8
    color: MyStyle.colorBackground1
    opacity: 0.8

    property int widthSegmentControl
    property int heightSegmentControl: Screen.height*0.0333 //36
    property int rows: 1
    property var activeInt: [0, 0, 0]
    signal btnClickedmm
    signal btnClickedcm
    signal btnClicked10cm

    Rectangle{
        id: bgSegment
        z: 0
        x: /*4*/ Screen.width*0.002083 + (widthSegmentControl/3)*2
        y: /*4*/ Screen.height*0.0037
        width: widthSegmentControl/3 - Screen.width*0.00416 //8
        height: heightSegmentControl - Screen.heigth*0.0074 //8
        color: MyStyle.colorPrimary
        radius: Screen.width*0.002083 //4
        state: "mm"


        states: [
            State {
                name: "mm"
                PropertyChanges { target: bgSegment; x: /*4*/ Screen.width*0.002083 + (widthSegmentControl/3)*2 }
                PropertyChanges { target: sliderBoxText; color: "white"}
            },
            State {
                name: "cm"
                PropertyChanges { target: bgSegment; x: /*4*/ Screen.width*0.002083 + (widthSegmentControl/3)*1 }
                PropertyChanges { target: levelText; color: "white"}
            },
            State {
                name: "10cm"
                PropertyChanges { target: bgSegment; x: /*4*/ Screen.width*0.002083 }
                PropertyChanges { target: colorMapText; color: "white"}
            }
        ]
        transitions: [
            Transition {
                from: "*"
                to: "*"

                SequentialAnimation{
                    NumberAnimation {
                        target: bgSegment
                        property: "x"
                        duration: 350
                        easing.type: Easing.InOutQuart
                    }
                }
            }
        ]
    }



    Row {
        anchors.fill: parent
        spacing: 0
        layoutDirection: Qt.RightToLeft
        z:1
        Rectangle{
            id : bgSliderBox
            width: widthSegmentControl/3
            height: heightSegmentControl/rows
            color: "transparent"
            Text {
                id: sliderBoxText
                text: "10 واحد"
                color: MyStyle.colorPrimary
                anchors.centerIn: parent
                font.styleName: "Medium"
                font.pointSize: Screen.width*0.00625 //12
            }
            MouseArea{
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    bgSegment.state = "mm"
                    btnClickedmm()
                }
            }
        }

        Rectangle{
            id: bgLevel
            width: widthSegmentControl/3
            height: heightSegmentControl/rows
            color: "transparent"
            Text {
                id: levelText
                text: "100 واحد"
                color: MyStyle.colorPrimary
                anchors.centerIn: parent
                font.styleName: "Medium"
                font.pointSize: Screen.width*0.00625 //12
            }
            MouseArea{
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    bgSegment.state = "cm"
                    btnClickedcm()
                }
            }
        }

        Rectangle{
            id: bgColorMap
            width: widthSegmentControl/3
            height: heightSegmentControl/rows
            color: "transparent"
            Text {
                id: colorMapText
                text: "1000 واحد"
                color: MyStyle.colorPrimary
                anchors.centerIn: parent
                font.styleName: "Medium"
                font.pointSize: Screen.width*0.00625 //12
            }
            MouseArea{
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    bgSegment.state = "10cm"
                    btnClicked10cm()
                }
            }
        }
    }
}
