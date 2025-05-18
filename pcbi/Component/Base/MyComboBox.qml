import QtQuick 2.9
import QtQuick.Controls 2.5
import QtQuick.Controls.Universal 2.3
import QtQuick.Window 2.3
import "qrc:/"
    ComboBox{
        id : control
        signal entredSearch()

        property bool searchable: false
        property int spacingImageText: Screen.width*0.00208 //4

        Universal.theme:
            if (MyStyle.colorStyle === "1" || MyStyle.colorStyle === "2") Universal.Dark
            else if(MyStyle.colorStyle === "3" || MyStyle.colorStyle === "4") Universal.Light

        editable: searchable ? true : false
        height: Screen.width*0.025 //48
        font.pointSize: Screen.width*0.00625 //12
        LayoutMirroring.enabled: true

        background: Rectangle {
            id: bg
            border.width: Screen.width*0.001041 //2
            color: MyStyle.colorBgTextfield
            border.color: MyStyle.colorBgTextfield
            radius: Screen.width*0.0052 //10
        }

        delegate: ItemDelegate {
            width: control.width
            contentItem: Text {
                text: control.textRole ? (Array.isArray(control.model) ? modelData[control.textRole] : model[control.textRole]) : modelData
                color: MyStyle.colorText
                font.weight: control.currentIndex === index ? Font.DemiBold : Font.Normal
                font.pointSize: control.font.pointSize
            }
            highlighted: control.highlightedIndex === index
            hoverEnabled: control.hoverEnabled
        }

        Keys.onReleased:  { if (event.key === Qt.Key_Enter || event.key === Qt.Key_Return) {
                entredSearch()
                event.accepted=true
                popupResult.open()
            }
        }
        popup: Popup {
            id: popupResult
            y: control.y+control.height - Screen.height*0.009259 //10

            width: control.width
            height: Screen.height*0.2
            //implicitHeight: contentItem.implicitHeight
            padding: 1
            contentItem: ListView {
                clip: true
                implicitHeight: contentHeight
                model: control.popup.visible ? control.delegateModel : null
                currentIndex: control.highlightedIndex
                ScrollIndicator.vertical: ScrollIndicator { }
            }
            background: Rectangle {
                color: MyStyle.colorBgTextfield
                border.color: MyStyle.colorBackground
                radius: Screen.width*0.00416 //8
            }
        }
    }
