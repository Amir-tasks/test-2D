import QtQuick 2.0
import QtQuick.Controls 2.5
import QtQuick.Controls.Universal 2.3
import QtQuick.Window 2.3
import "qrc:/"

ComboBox{
    id : item
    Universal.theme:
        if (MyStyle.colorStyle === "1" || MyStyle.colorStyle === "2") Universal.Dark
        else if(MyStyle.colorStyle === "3" || MyStyle.colorStyle === "4") Universal.Light

    property int spacingImageText: Screen.width*0.00208 //4
    implicitHeight: Screen.width*0.025 //48
    font.pointSize: Screen.width*0.00625 //12
    LayoutMirroring.enabled: true

    background: Rectangle {
        id: bg
        border.width: Screen.width*0.00104 //2
        color: MyStyle.colorBgTextfield
        border.color: MyStyle.colorBgTextfield
        radius: Screen.width*0.0052 //10
    }

    delegate: ItemDelegate{
        width: item.width
        height: item.height
        highlighted: item.highlightedIndex === index
        Rectangle{
            anchors.fill: parent
            color: "transparent"
            Text {
                anchors{
                    verticalCenter: parent.verticalCenter
                    right: parent.right
                    rightMargin: Screen.width*0.00625 //12
                }
                text: textLabel
                color: MyStyle.colorText
            }
            Image {
                anchors{
                    verticalCenter: parent.verticalCenter
                    left: parent.left
                    leftMargin: Screen.width*0.00208 //4
                }
                width: Screen.width*0.0625 //40*3
                height: Screen.height*0.037 //40
                source: imageSource
            }
        }
    }
}
