import QtQuick 2.9
import QtQuick.Controls 2.5
import QtQuick.Window 2.12

Item {

    signal zoomOutClicked()

    property int widthToolbar
    //property int heightToolbar
    property int spacing

    Column{
        id:toolbar
        width: widthToolbar

        ButtonVertical{
            id: zoomout
            widthButton: parent.width-Screen.width*0.0125 //24
            heightButton: parent.width-Screen.width*0.0125 //24
            sourceIcon: "qrc:/icons/zoom-out.svg"

            ToolTip.text: "کوچک‌نمایی"
            bgColorButton : MyStyle.colorPrimary
            hoverColorBgButton : MyStyle.colorPrimaryLight
            onBtnClicked: {
                toolbar.state = "zoomout"
                zoomOutClicked()
            }
        }

    }

}
