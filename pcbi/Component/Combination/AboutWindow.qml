import QtQuick 2.9
import QtQuick.Controls 2.5
import QtQuick.Window 2.15
import "qrc:/"
import "../Base"

Popup{
    id: about
    anchors.centerIn: parent
    focus: true
    modal: true
    height: columnContent.height
    width: Screen.width*0.3
    padding: 0
    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }
    Column{
        id: columnContent
        width: parent.width
        spacing: Screen.height*0.01481 //16
        padding: Screen.height*0.01481 //16
        Row{
            height: Screen.height*0.0333 //36
            width: parent.width-parent.padding*2
            layoutDirection: Qt.RightToLeft
            spacing: Screen.width*0.00625 //12
            Image{
                height: parent.height
                width: height
                source : "qrc:/Images/logo.png"
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                width: parent.width-parent.padding*2
                horizontalAlignment: Text.AlignHCenter
                text: "شرکت آرمان موج فناور"
                color: MyStyle.colorText
                font.pixelSize: Screen.width*0.01041 //20
                font.styleName: "Bold"
            }

        }
        Rectangle{
            width: parent.width-parent.padding*2
            height: 1 + Screen.height*0.000925 //1
            color: MyStyle.colorPrimary
        }
        Text {
            width: parent.width-parent.padding*2
            horizontalAlignment: Text.AlignRight
            text: "نرم افزار "+ArmanClass.getCname()+"-"+ArmanClass.getPname()+" نسخه "+ArmanClass.getVersion()
            color: MyStyle.colorText
        }
        Rectangle{
            width: parent.width-parent.padding*2
            height: 1 + Screen.height*0.000925 //1
            color: MyStyle.colorPrimary
        }
        Text {
            width: parent.width-parent.padding*2
            horizontalAlignment: Text.AlignRight
            text: "شماره تماس : ۰۲۱۴۴۹۹۴۱۲۵\nپست الکترونیک:  admin@armanmoj.com \n"+
                  "آدرس : تهران کیلومتر ۱۹ بزرگراه مخصوص ( بزرگراه شهید لشگری ) کوچه درخشان پلاک ۸ "
            color: MyStyle.colorText
        }
        MyButton{
            widthButton : Screen.width*0.075 //48*3
            heightButton : Screen.height*0.0444  //48
            radiusButton : Screen.width*0.00625 //12
            textButton : "باشه"
            onBtnClicked: about.close()
        }
    }
}


