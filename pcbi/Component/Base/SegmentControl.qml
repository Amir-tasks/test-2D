import QtQuick 2.0
import "qrc:/"
import QtQuick.Window 2.12

Rectangle{

    width: widthSegmentControl
    height : heightSegmentControl
    border.width: Screen.width*0.00104 //2
    border.color: MyStyle.colorPrimary
    radius: Screen.width*0.00416 //8
    color: MyStyle.colorBackground1
    opacity: 0.8

    property int widthSegmentControl
    property int heightSegmentControl: Screen.height*0.04814 //52
    property int rows: 1
    property var activeInt: [0, 0, 0, 0, 0, 0]
    signal btnClickedBrightness
    signal btnClickedMedian
    signal btnClickedLevel
    signal btnClickedColorMap
    signal btnClickedContrast
    signal btnClickedSharpness
    signal btnClickedLabel
    signal btnClickedadvanceEditor

    Rectangle{
        id: bgSegment
        z: 0
        x: /*4*/ Screen.width*0.00208 + (widthSegmentControl/5)*2
        y: /*4*/ Screen.height*0.0037
        width: widthSegmentControl/5 - Screen.width*0.00416 //8
        height: heightSegmentControl - Screen.height*0.0074 //8
        color: MyStyle.colorPrimary
        radius: Screen.width*0.00208 //4
        state: "label"


        states: [
            State {
                name: "label"
                PropertyChanges { target: bgSegment; x: 4 + (widthSegmentControl/5)*4}
                PropertyChanges { target: labelText; color: "white"}
            },
            State {
                name: "sliderBox"
                PropertyChanges { target: bgSegment; x: Screen.width*0.00208 /*4*/ + (widthSegmentControl/5)*3 }
                PropertyChanges { target: sliderBoxText; color: "white"}
            },
            State {
                name: "level"
                PropertyChanges { target: bgSegment; x: Screen.width*0.00208 /*4*/ + (widthSegmentControl/5)*2 }
                PropertyChanges { target: levelText; color: "white"}
            },
            State {
                name: "colorMap"
                PropertyChanges { target: bgSegment; x: Screen.width*0.00208 /*4*/ + (widthSegmentControl/5)*1}
                PropertyChanges { target: colorMapText; color: "white"}
            },
            State {
                name: "advanceEditor"
                PropertyChanges { target: bgSegment; x: Screen.width*0.00208 /*4*/ }
                PropertyChanges { target: advanceEditorText; color: "white"}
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
            id : bgDescription
            width: widthSegmentControl/5
            height: heightSegmentControl/rows
            color: "transparent"
            Text {
                id: labelText
                text: "برچسب"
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
                    bgSegment.state = "label"
                    btnClickedLabel()
                }
            }
        }

        Rectangle{
            id : bgSliderBox
            width: widthSegmentControl/5
            height: heightSegmentControl/rows
            color: "transparent"
            Text {
                id: sliderBoxText
                text: "روشنایی"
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
                    bgSegment.state = "sliderBox"
                    btnClickedBrightness()
                }
            }
        }

        Rectangle{
            id: bgLevel
            width: widthSegmentControl/5
            height: heightSegmentControl/rows
            color: "transparent"
            Text {
                id: levelText
                text: "لول"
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
                    bgSegment.state = "level"
                    btnClickedLevel()
                }
            }

        }

        Rectangle{
            id: bgColorMap
            width: widthSegmentControl/5
            height: heightSegmentControl/rows
            color: "transparent"
            Text {
                id: colorMapText
                text: "نقشه‌رنگی"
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
                    bgSegment.state = "colorMap"
                    btnClickedColorMap()
                }
            }
        }

        Rectangle{
                    id: bgAdvanceEditor
                    width: widthSegmentControl/5
                    height: heightSegmentControl/rows
                    color: "transparent"
                    Text {
                        id: advanceEditorText
                        text: "پیشرفته"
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
                            bgSegment.state = "advanceEditor"
                            btnClickedadvanceEditor()
                        }
                    }
                }
    }
}
