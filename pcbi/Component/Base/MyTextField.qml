import QtQuick 2.9
import QtQuick.Controls 2.5
import QtQuick.Window 2.3
import "qrc:/"
TextField{
    id: itemtf
    placeholderTextColor: MyStyle.colorPlaceHolderText
    height: Screen.height*0.04444 //48
    color: MyStyle.colorText
    font.pointSize: Screen.width*0.00625 //12
    selectByMouse: true
    activeFocusOnTab: true
//    validator: RegExpValidator { regExp: /[^'"\\\/]+/}
    validator: RegExpValidator { regExp: /[^'"\\]+/}
//    MouseArea {
//        anchors.fill: parent
//        hoverEnabled: true
//        onHoveredChanged: {
//            if (containsMouse) {
//                bg.state = "hovered"
//            } else {
//                bg.state = "unhovered"
//            }
//        }
//        onPressed: {
//            bg.state = "selected"
//        }
//        onPressedChanged: {
//            bg.state = "selected"
//        }
//        onClicked: {
//            itemtf.forceActiveFocus();
//        }
//    }

    background: Rectangle {
        id: bg
        border.width: Screen.width*0.00104 //2
        color: MyStyle.colorBgTextfield
        border.color: (itemtf.activeFocus === true) ? MyStyle.colorPrimary : MyStyle.colorBgTextfield
        radius: Screen.width*0.005208 //10
        states: [
            State {
                name: "hovered"
                PropertyChanges {
                    target: bg
                    border.color: MyStyle.colorPrimary
                }
            },
            State {
                name: "unhovered"
                PropertyChanges {
                    target: bg
                    border.color: MyStyle.colorBgTextfield
                }
            },
            State {
                name: "selected"
                PropertyChanges {
                    target: bg
                    border.color: MyStyle.colorPrimary
                }
            }

        ]
        transitions: [
            Transition {
                from: "*"
                to: "*"
                PropertyAnimation {
                    property: "border.color"
                    duration: 200
                    easing.type: Easing.InOutQuint
                }
            }
        ]
    }
}
