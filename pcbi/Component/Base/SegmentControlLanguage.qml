import QtQuick 2.9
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

    property int widthSegmentControl
    property int heightSegmentControl: Screen.width*0.01875 //36
    property int rows: 1
    property var activeInt: [0, 0]

    property string stateLanguage: "en"//(ArmanClass.getlanguage() === "us") ? "en" : "fa"
    signal btnClickedfa
    signal btnClickeden

    Rectangle{
        id: bgSegment
        z: 0
        x: /*4*/ Screen.width*0.00208 + (widthSegmentControl/2)*1
        y: /*4*/ Screen.height*0.0037
        width: widthSegmentControl/2 - Screen.width*0.00416 //8
        height: heightSegmentControl - Screen.height*0.0074 //8
        color: MyStyle.colorPrimary
        radius: Screen.width*0.00208 //4
        state: stateLanguage



        states: [
            State {
                name: "fa"
                PropertyChanges { target: bgSegment; x: Screen.width*0.00208 /*4*/+ (widthSegmentControl/2)*1 }
                PropertyChanges { target: sliderBoxText; color: "white"}
            },
            State {
                name: "en"
                PropertyChanges { target: bgSegment; x: Screen.width*0.00208 /*4*/ + (2)*0 }
                PropertyChanges { target: levelText; color: "white"}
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
            id : bgSliderBox
            width: widthSegmentControl/2
            height: heightSegmentControl/rows
            color: "transparent"
            Text {
                id: sliderBoxText
                text: "FA"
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
                    stateLanguage = "fa"
                    ArmanClass.changelaguage("ir")
                    console.log("language ir ", ArmanClass.getlanguage())
                }
            }
        }

        Rectangle{
            id: bgLevel
            width: widthSegmentControl/2
            height: heightSegmentControl/rows
            color: "transparent"
            Text {
                id: levelText
                text: "EN"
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
                    stateLanguage = "en"
                    ArmanClass.changelaguage("us")
                    console.log("language us ", ArmanClass.getlanguage())
                }
            }
        }
    }

}
