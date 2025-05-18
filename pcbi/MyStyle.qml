pragma Singleton
import QtQuick 2.0
import QtQuick.Controls.Material 2.3

QtObject {

    property string colorStyle

    property color colorBackgroundDarkTheme1: "#1B2028"
    property color colorPrimaryDarkTheme: "#0071FF"

    property color colorBackgroundDark1Theme1: "#242740"
    property color colorPrimaryDark1Theme: "#7283F8"

    property color colorBackgroundLight1Theme1: "#E4DCCF"
    property color colorPrimaryLight1Theme: "#576F72"

    property color colorPrimaryLightTheme: "#2aa5ed"
    property color colorBackgroundLightTheme1: "white"

    //Color
    property color colorBackground:
    if(colorStyle === "1") "#323741"
    else if(colorStyle === "2") "#30324F"
    else if (colorStyle === "3") "#E6E6E6"
    else if (colorStyle === "4") "white"
    else {"#323741"}

    property color colorBackground1:
    if(colorStyle === "1") "#1B2028"
    else if(colorStyle === "2") "#242740"
    else if (colorStyle === "3") "white"
    else if (colorStyle === "4") "#DDDED9"
    else {"#1B2028"}

    property color colorBackgroundTable:
    if(colorStyle === "1") "#1B2028"
    else if(colorStyle === "2") "#242740"
    else if (colorStyle === "3") "#d4edfb"
    else if (colorStyle === "4") "#D7E6E6"
    else {"#1B2028"}

    property color colorPrimary:
    if(colorStyle === "1") "#0071FF"
    else if(colorStyle === "2") "#7283F8"
    else if (colorStyle === "3") "#2aa5ed"
    else if (colorStyle === "4") "#179591"
    else {"#0071FF"}

    property color colorPrimaryLight:
    if(colorStyle === "1") "#7fb8ff"
    else if(colorStyle === "2") "#9ca8fa"
    else if (colorStyle === "3") "#69c0f2"
//    else if (colorStyle === "4") "#9aa8aa"
    else if (colorStyle === "4") "#9ab2aa"
    else {"#7fb8ff"}

    property color colorPrimaryDark:
    if(colorStyle === "1") "#004fb2"
    else if(colorStyle === "2") "#444e94"
    else if (colorStyle === "3") "#10425e"
    else if (colorStyle === "4") "#344244"
    //#345344
    else {"#004fb2"}

    property color colorPrimaryOpacity20:
    if(colorStyle === "1") "#40004fb2"
    else if(colorStyle === "2") "#40444e94"
    else if (colorStyle === "3") "#4010425e"
    else if (colorStyle === "4") "#40344244"
    else {"#40004fb2"}

    property color colorNeutral:
    if(colorStyle === "1") "#B0BEC5"
    else if(colorStyle === "2") "#B0BEC5"
    else if (colorStyle === "3") "#2b4c59"
    else if (colorStyle === "4") "#2b4c59"
    else {"#B0BEC5"}

    property color colorNeutral50:
    if(colorStyle === "1") "#dfe5e7"
    else if(colorStyle === "2") "#dfe5e7"
    else if (colorStyle === "3") "#2b4c59"
    else if (colorStyle === "4") "#2b4c59"
    else {"#dfe5e7"}

    property color colorErorr:
    if(colorStyle === "1") "red"
    else if(colorStyle === "2") "red"
    else if (colorStyle === "3") "red"
    else if (colorStyle === "4") "red"
    else {"red"}

    property color colorErorrLight:
    if(colorStyle === "1") "#ef5350"
    else if(colorStyle === "2") "#ef5350"
    else if (colorStyle === "3") "#ef5350"
    else if (colorStyle === "4") "#ef5350"
    else {"#ef5350"}

    property color colorErorrDark:
    if(colorStyle === "1") "#c62828"
    else if(colorStyle === "2") "#c62828"
    else if (colorStyle === "3") "#c62828"
    else if (colorStyle === "4") "#c62828"
    else {"#c62828"}

    property color colorWarning:
    if(colorStyle === "1") "#F2B83F"
    else if(colorStyle === "2") "#F2B83F"
    else if (colorStyle === "3") "#AE7808"
    else if (colorStyle === "4") "#AE7808"
    else {"#F2B83F"}

    property color colorWarningLight:
    if(colorStyle === "1") "#f7d48b"
    else if(colorStyle === "2") "#f7d48b"
    else if (colorStyle === "3") "#f7d48b"
    else if (colorStyle === "4") "#f7d48b"
    else {"#f7d48b"}

    property color colorWarningDark:
    if(colorStyle === "1") "#F2A835"
    else if(colorStyle === "2") "#F2A835"
    else if (colorStyle === "3") "#F2A835"
    else if (colorStyle === "4") "#F2A835"
    else {"#F2A835"}

    property color colorSuccess:
    if(colorStyle === "1") "#68BB6D"
    else if(colorStyle === "2") "#68BB6D"
    else if (colorStyle === "3") "#0C9512"
    else if (colorStyle === "4") "#0C9512"
    else {"#68BB6D"}

    property color colorSuccessLight:
    if(colorStyle === "1") "#a4d6a7"
    else if(colorStyle === "2") "#a4d6a7"
    else if (colorStyle === "3") "#8fda92"
    else if (colorStyle === "4") "#8fda92"
    else {"#a4d6a7"}

    property color colorSuccessDark:
    if(colorStyle === "1") "#3e7041"
    else if(colorStyle === "2") "#3e7041"
    else if (colorStyle === "3") "#29742c"
    else if (colorStyle === "4") "#29742c"
    else {"#3e7041"}

    property color colorInfo:
    if(colorStyle === "1") "#69B4FA"
    else if(colorStyle === "2") "#69B4FA"
    else if (colorStyle === "3") "#3492F9"
    else if (colorStyle === "4") "#3492F9"
    else {"#69B4FA"}

    property color colorInfoLight:
    if(colorStyle === "1") "#a5d2fc"
    else if(colorStyle === "2") "#a5d2fc"
    else if (colorStyle === "3") "#99c8fc"
    else if (colorStyle === "4") "#99c8fc"
    else {"#a5d2fc"}

    property color colorInfoDark:
    if(colorStyle === "1") "#3f6c96"
    else if(colorStyle === "2") "#3f6c96"
    else if (colorStyle === "3") "#1a497c"
    else if (colorStyle === "4") "#1a497c"
    else {"#3f6c96"}

    //    property color colorSeconly:
    //    if(colorStyle === "dark") "#134F96"
    //    else if (colorStyle === "light") "#2b4c59"
    //    else if (colorStyle === "light1") "#576F72"

    property color colorText:
    if(colorStyle === "1") "white"
    else if(colorStyle === "2") "white"
    else if (colorStyle === "3") "black"
    else if (colorStyle === "4") "black"
    else {"white"}

    property color colorPlaceHolderText:
    if(colorStyle === "1") "#dddddd"
    else if(colorStyle === "2") "#dddddd"
    else if (colorStyle === "3") "gray"
    else if (colorStyle === "4") "gray"
    else {"#dddddd"}

    property color colorBgTextfield:
    if(colorStyle === "1") "#2c313c"
    else if(colorStyle === "2") "#1C1F33"
    else if (colorStyle === "3") "#cfcfcf"
    else if (colorStyle === "4") "#e6e6e6"
    else {"#2c313c"}

    //property color colorSuccess: "#00c851"

    //Erorr , warning , Info , Success

    //Margin
    property int marginTextContrllBox: 16
    Component.onCompleted: {
                    let theme=DatabaseHandler.getTheme()
                    if(theme===-1) {
                            ArmanClass.showAlertPopup("خطای خواندن تم پیش فرض(کد خطا: ۲۲۰)")
                            colorStyle=1
                    }
                    else colorStyle=theme;
            }
}
