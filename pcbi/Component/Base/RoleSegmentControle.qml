import QtQuick 2.0
import "qrc:/"
import QtQuick.Window 2.12

Rectangle{
    id: mainRec
    width: widthSegmentControl - Screen.width*0.0125 //24
    height : heightSegmentControl
    border.width: Screen.width*0.0010416 //2
    border.color: MyStyle.colorPrimary
    radius: Screen.width*0.00416 //8
    color: MyStyle.colorBackground1
    opacity: 1

    property int widthSegmentControl /*:parent.width*/
    property int heightSegmentControl: Screen.height*0.044 //48
    property var status /*:switch user["role"]*/
    //    property int rows: 1

    function findrole (roleNumber){
        switch (roleNumber) {
        case "ادمین":
            // technically not an error
            status="Admin"
            break
        case "اپراتور":
            status ="Operator"
            break
        case "تصویر‌بردار":
            status= "ImageOperator"
            break
        }
    }

    signal btnClickedAdmin
    signal btnClickedOperator
    signal btnClickedImageOperator

    Rectangle{
        id: bgSegment
        z: 0
        x: (widthSegmentControl/3) + Screen.width*0.00208 //4
        y: Screen.height*0.0037 //4
        width: widthSegmentControl/3 - Screen.width*0.00416 //8
        height: heightSegmentControl - Screen.height*0.0074 //8
        color: MyStyle.colorPrimary
        radius: Screen.width*0.00416 //8
        opacity: 0.5
        state: (status) ? status :  "default"
        states: [
            State {
                name: "default"
                PropertyChanges { target: bgSegment; opacity:0 }
            },
            State {
                name: "Admin"
                PropertyChanges { target: bgSegment; x:4+ (widthSegmentControl/3)*2 }
                PropertyChanges { target: adminText; color: "white"}
            },
            State {
                name: "Operator"
                PropertyChanges { target: bgSegment; x  :4+( widthSegmentControl/3) }
                PropertyChanges { target: operatorText; color: "white"}
            },
            State {
                name: "ImageOperator"
                PropertyChanges { target: bgSegment; x: 4 }
                PropertyChanges { target: imageOperatorText; color: "white"}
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
        layoutDirection: Qt.LeftToRight
        z:1
        Rectangle{
            id : bgAdmin
            width: widthSegmentControl/3
            height: heightSegmentControl/*/rows*/
            color: "transparent"
            Text {
                id: adminText
                text: "ادمین"
                color: MyStyle.colorPrimary
                anchors.centerIn: parent
                font.styleName: "Medium"
                font.pointSize: Screen.width*0.00729 //14
            }
            MouseArea{
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    bgSegment.state = "Admin"
                    btnClickedAdmin()
                }
            }
        }

        Rectangle{
            id: bgOperator
            width: widthSegmentControl/3
            height: heightSegmentControl/*/rows*/
            color: "transparent"
            Text {
                id: operatorText
                text: "اپراتور"
                color: MyStyle.colorPrimary
                anchors.centerIn: parent
                font.styleName: "Medium"
                font.pointSize: Screen.width*0.00729 //14
            }
            MouseArea{
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    bgSegment.state = "Operator"
                    btnClickedOperator()
                }
            }

        }

        Rectangle{
            id: bgImageOperator
            width: widthSegmentControl/3
            height: heightSegmentControl
            color: "transparent"
            Text {
                id: imageOperatorText
                text: "تصویربردار"
                color: MyStyle.colorPrimary
                anchors.centerIn: parent
                font.styleName: "Medium"
                font.pointSize: Screen.width*0.00729 //14
            }
            MouseArea{
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    bgSegment.state = "ImageOperator"
                    btnClickedImageOperator()
                }
            }
        }
    }
}
