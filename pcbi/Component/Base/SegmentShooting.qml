import QtQuick 2.0
import "qrc:/"
import QtQuick.Window 2.3

Rectangle{

    LayoutMirroring.enabled: false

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
    property var activeInt: [0, 0]
    signal btnClickedmm
    signal btnClickedcm
    signal btnClicked10cm
    property bool automatic: false
    signal btnNonAutomatic
    signal btnAutomatic

    Rectangle{
        id: bgSegment
        z: 0
        x: /*4*/ Screen.width*0.002083 + (widthSegmentControl/2)*1
        y: /*4*/ Screen.height*0.0037
        width: widthSegmentControl/2 - Screen.width*0.00416 //8
        height: heightSegmentControl - Screen.heigth*0.0074 //8
        color: MyStyle.colorPrimary
        radius: Screen.width*0.002083 //4
        state: "automatic"

        states: [
            State {
                name: "manual"
                PropertyChanges { target: bgSegment; x: /*4*/ Screen.width*0.002083 + (widthSegmentControl/2)*1 }
                PropertyChanges { target: manualText; color: "white"}
            },
            State {
                name: "automatic"
                PropertyChanges { target: bgSegment;x: /*4*/ Screen.width*0.002083 + (2)*0 }
                PropertyChanges { target: automaticText; color: "white"}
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
            id : bgAutomatic
            width: widthSegmentControl/2
            height: heightSegmentControl/rows
            color: "transparent"
            Text {
                id: automaticText
                text: "خودکار"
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
                    bgSegment.state = "automatic"
                    btnClickedmm()
                    automatic = true
                    CCUHandler.setAutomatiOrManual(automatic)
                }
            }
        }

        Rectangle{
            id: bgManual
            width: widthSegmentControl/2
            height: heightSegmentControl/rows
            color: "transparent"
            Text {
                id: manualText
                text: "دستی"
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
                    bgSegment.state = "manual"
                    btnClickedcm()
                    automatic = false
                    CCUHandler.setAutomatiOrManual(automatic)
                }
            }
        }
    }
}
