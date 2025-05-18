import QtQuick 2.0
import "qrc:/"
import QtQuick.Window 2.12

Rectangle{

    LayoutMirroring.enabled: false

    width: widthSegmentControl
    height : heightSegmentControl
    border.width: Screen.width*0.00104 //2
    border.color: MyStyle.colorPrimary
    radius: Screen.width*0.00416 //8
    color: MyStyle.colorBackground1
    opacity: 0.8
    property int cameratype :1
    property int widthSegmentControl
    property int heightSegmentControl: Screen.width*0.01875 //36
    property int rows: 1
    property var activeInt: [0, 0]
    signal btnVisibleClicked
    signal btnInvisibleClicked
    signal btnClicked10cm
    signal btnClicked


    Rectangle{
        id: bgSegment
        z: 0
        x: /*4*/ Screen.width*0.00208 + (widthSegmentControl/2)*1
        y: /*4*/ Screen.height*0.0037
        width: widthSegmentControl/2 - Screen.width*0.00416 //8
        height: heightSegmentControl - Screen.height*0.0074 //8
        color: MyStyle.colorPrimary
        radius: Screen.width*0.00208 //4
        state: "picture"

        states: [
            State {
                name: "picture"
                PropertyChanges { target: bgSegment; x: Screen.width*0.00208 /*4*/+ (widthSegmentControl/2)*1 }
                PropertyChanges { target: pictureText; color: "white"}
            },
            State {
                name: "visible"
                PropertyChanges { target: bgSegment; x: Screen.width*0.00208 /*4*/+ (2)*0 }
                PropertyChanges { target: visibleText; color: "white"}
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

        z:1
        Rectangle{
            id : bgVisible
            width: widthSegmentControl/2
            height: heightSegmentControl/rows
            color: "transparent"

            Text {
                id: visibleText
                text: "تصویر مرئی"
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
                    cameratype=0
                    bgSegment.state = "visible"
//                    btnClicked()
                    btnVisibleClicked()
                }
            }
        }

        Rectangle{
            id: bgPicture
            width: widthSegmentControl/2
            height: heightSegmentControl/rows
            color: "transparent"
            Text {
                id: pictureText
                text: "تصویر ایکس"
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
                    cameratype=1
                    bgSegment.state = "picture"
//                    btnClicked()
                    btnInvisibleClicked()
                }
            }
        }
    }
}
