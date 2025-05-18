import QtQuick 2.9
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.15
import "qrc:/"

Rectangle {
    id: item
    color: "transparent"
    width: widthButton
    height: heightButton
    radius: radiusButton
    state: "default"

    property int widthButton
    property int heightButton
    property int radiusButton : widthButton*0.20 //12
    property int widthBorderButton : 0
    property int fontPointSize : widthButton*0.24 //14
    property int spacingTextIcon: widthButton*0.12 //8
    property int sizeIcon : widthButton*0.44 //24
    property bool pressedButton: false
    property bool loading: false
    property bool disableButton: false
    property string textButton : ""
    property string sourceIcon : ""
    property color colorTextButton : MyStyle.colorText
    property color bgColorButton : (disableButton == false) ? MyStyle.colorPrimary : "gray"
    property color hoverColorBgButton : MyStyle.colorPrimaryLight
    property color hoverColorTextButton  : "white"
    property color borderColorButton : MyStyle.colorPrimary
    property color hoverColorBorderButton : "transparent"
    signal btnClicked()

    Column{
        width: parent.width
        anchors.verticalCenter: parent.verticalCenter
        spacing: spacingTextIcon
        padding: widthButton*0.20 //12

        Image {
            id: iconButton
            width: sizeIcon
            height: sizeIcon
            anchors.horizontalCenter: parent.horizontalCenter
            source: sourceIcon
            property color colorIconButton: colorTextButton
            ColorOverlay {
                anchors.fill: iconButton
                source: iconButton
                color: iconButton.colorIconButton
            }
        }

        Text {
            id: textBtn
            visible: (textButton == "") ? false : true
            text: textButton
            anchors.horizontalCenter: parent.horizontalCenter
            font.pixelSize: fontPointSize
            color: colorTextButton
        }
    }

    MouseArea{
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onHoveredChanged: {
            if (containsMouse && item.state != "clicked") {
                item.state = "hovered"
            } else if (item.state != "clicked") {
                item.state = "default"
            }
        }
        onPressed: {
            item.state = "clicked"
            btnClicked()
        }
    }

    states: [
        State {
            name: "default"
            PropertyChanges { target: item; color: "transparent" }
            PropertyChanges { target: iconButton; colorIconButton: colorTextButton }
            PropertyChanges { target: textBtn; color: colorTextButton  }
        },
        State {
            name: "hovered"
            PropertyChanges { target: item; color: MyStyle.colorPrimaryLight }
            PropertyChanges { target: iconButton; colorIconButton: MyStyle.colorBackground  }
            PropertyChanges { target: textBtn; color: MyStyle.colorBackground  }
        },
        State {
            name: "clicked"
            PropertyChanges { target: item; color: MyStyle.colorPrimary }
            PropertyChanges { target: iconButton; colorIconButton: MyStyle.colorBackground  }
            PropertyChanges { target: textBtn; color: MyStyle.colorBackground  }
        }
    ]

    transitions: [
        Transition {
            from: "*"
            to: "*"
            PropertyAnimation {
                property: "color"
                duration: 0
                easing.type: Easing.InOutQuint
            }
        }
    ]
}
