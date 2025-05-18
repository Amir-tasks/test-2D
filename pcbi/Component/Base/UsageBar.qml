import QtQuick 2.12
import QtGraphicalEffects 1.15
import "qrc:/"
import QtQuick.Window 2.3

Item {
    Rectangle{
        x:0
        y:0
        width: parent.width - Screen.width*0.06875 //132
        height: Screen.height*0.00925 //10
        radius: Screen.width*0.0026 //5
        color: MyStyle.colorBackground1
    }
    Rectangle{
        x:0
        y:0
        width: (parent.width - Screen.width*0.06875  /*132*/)(8/32)
        height: Screen.height*0.00925 //10
        radius: Screen.width*0.0026 //5
        color: MyStyle.colorPrimary
    }
}
