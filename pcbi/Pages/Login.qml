import QtQuick 2.9
import QtQuick.Window 2.3
import QtGraphicalEffects 1.15
import QtQuick.Controls 2.2
import QtQuick.Controls.Universal 2.3
import QtQuick.Layouts 1.3
import "qrc:/"
import "qrc:/Component/Base/"
import "qrc:/Component/Combination/"
import "./"

Item {
    id:loginPage

    Component.onCompleted: {
        CCUHandler.initializeAll();
        CCUHandler.cState()
        GCUHandler.cState()
        ArmanClass.changelaguage("us")
    }

    AlertPopupWithAction{
        id: popupAlertExit
        anchors.centerIn: loginPage
        height: Screen.height/6
        modal: true
        focus: true
        textAlert: "آیا میخواهید نرم افزار بسته شود؟"
        onOkBtnClicked: Qt.quit()

    }

    PopupLoadingAutomaticShooting{
        id: idPopupLoadingAutomaticShooting
        anchors.centerIn: parent
    }

    property int widthLogin: Screen.width
    property int heightLogin: Screen.height
    property int loginId
    property variant win;
    signal btnLoginClicked(int uid,var username)
    signal logout()

    function toEnglishDigits(str) {
        const persianNumbers = ["۱", "۲", "۳", "۴", "۵", "۶", "۷", "۸", "۹", "۰"]
        const arabicNumbers = ["١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩", "٠"]
        const englishNumbers = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]

        return str.split("").map(c => englishNumbers[persianNumbers.indexOf(c)] ||
                                 englishNumbers[arabicNumbers.indexOf(c)] || c).join("")
    }

    MyButton{
        id : exitBtn
        widthButton: Screen.height*0.0333 //36
        heightButton: Screen.height*0.0333 //36
        anchors.top: parent.top
        anchors.topMargin: Screen.height*0.0148 //16
        anchors.right: parent.right
        anchors.rightMargin: Screen.width*0.00833//16
        sourceIcon: "qrc:/icons/signout.svg"
        bgColorButton : MyStyle.colorErorr
        hoverColorBgButton : MyStyle.colorErorrLight
        onBtnClicked: popupAlertExit.open()
    }

    ColumnLayout{
        width: Screen.width; height: Screen.height*3/4
        spacing: Screen.height*0.0592 //64
        anchors{
            top: parent.top
            topMargin: Screen.height*0.0592 //64
        }

        Image {
            width: (Screen.width)*0.1
            fillMode: Image.PreserveAspectFit
            source: "qrc:/Images/logo.png"
            Layout.alignment: Qt.AlignHCenter
        }

        Text {
            text: "نرم‌افزار جامع تصویربرداری با پرتوی ایکس\n\t"+ArmanClass.getCname()+"-"+ArmanClass.getPname()+" نسخه "+ArmanClass.getVersion()
            font.styleName: "Bold"
            font.pointSize: Screen.width*0.00833 //16
            color: MyStyle.colorText
            Layout.alignment: Qt.AlignHCenter
        }

        Rectangle{
            id : rect
            width: Screen.width/4; height: Screen.height/2.5
            color: MyStyle.colorBackground
            radius:Screen.width*0.0148 //16
            Layout.alignment: Qt.AlignHCenter
            Column{
                Rectangle{
                    width: Screen.width/4; height: Screen.height/12
                    color: "transparent"
                    Text {
                        id: name
                        text: "ورود"
                        color: MyStyle.colorText
                        font.pointSize: Screen.width*0.00833 //16
                        font.styleName: "Medium"
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Rectangle{
                    width: parent.width; height: Screen.height/12
                    color: "transparent"
                    MyTextField{
                        id: usernameInput
                        placeholderText: "نام کاربری"
                        anchors.centerIn: parent
                        width: parent.width - Screen.width*0.0333//64
                    }
                }

                Rectangle{
                    width: parent.width; height: Screen.height/12
                    color: "transparent"
                    MyTextField{
                        id: passwordInput
                        placeholderText: "رمز عبور"
                        anchors.centerIn: parent
                        width: parent.width - Screen.width*0.0333//64
                        echoMode: TextInput.Password
                    }
                }
            }

            Rectangle{
                width: parent.width; height: Screen.height/8
                color: "transparent"
                anchors.bottom: rect.bottom;

                MyButton{
                    id:loginbtn
                    widthButton : parent.width - Screen.width*0.0333 //64
                    heightButton : Screen.height*0.0592 //64
                    textButton : "ورود"
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom; anchors.bottomMargin: Screen.height*0.03333//36
                    onBtnClicked: {
                            let errorcode=DatabaseHandler.defaultUserHandler()
                            if(errorcode===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۲۵)")
//                            console.log("errorcode = "+errorcode)
                            if(passwordInput.text === "" || usernameInput.text === ""){
                                if(ArmanClass.getDebugMode()){
                                    usernameInput.text="admin"
                                    passwordInput.text="admin"
                                }
                                else{ArmanClass.showAlertPopup("لطفا نام‌کاربری و رمزعبور خود را وارد کنید.")
                                    return
                                }
                            }
//                        }
                        loginId = DatabaseHandler.getUserFromLogin(toEnglishDigits(usernameInput.text) ,toEnglishDigits(passwordInput.text))
                        if (loginId === -1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۲۳)")
                        else if (loginId === 0) ArmanClass.showAlertPopup("نام کاربری و یا رمز عبور اشتباه است")
                        else btnLoginClicked(loginId,usernameInput.text)
                    }
                }

}
            layer.enabled: true
            layer.effect: DropShadow {
                color: "#aa000000"
                opacity: 0.5
                radius: Screen.width*0.00416//8
                samples: 17
                transparentBorder: true
                horizontalOffset: Screen.width*0.00104 //2
                verticalOffset: Screen.height*0.00185 //2
                smooth: true
            }
            Keys.onReturnPressed: loginbtn.btnClicked()
            Keys.onEnterPressed:  loginbtn.btnClicked()
        }
    }
    Timer{
        id:timer2
        interval: 5000
        running: popupDatabaseConnErr.visible;
        repeat: true
        onTriggered:{
            popupDatabaseConnErr.textDots= ""
            if(DatabaseHandler.databaseConnectionStatus()===-1)
                popupDatabaseConnErr.visible=true;
            else {
                running=false
                timer1.running=false
                ArmanClass.restartApp()
            }
        }
    }

    Timer{
        id:timer1
        interval: 500
        running: timer2.running
        repeat: true
        onTriggered:{
            popupDatabaseConnErr.textDots+="."
            }
        }

    AlertPopup{
        id: popupDatabaseConnErr
        visible:(DatabaseHandler.databaseConnectionStatus()===-1)?true:false
        closePolicy: Popup.NoAutoClose
        anchors.centerIn: parent
        width: Screen.width/6
        height: Screen.height/6
        textDotsVisible:true
        textDots:""
        modal: true
        focus: true
        textAlert: "خطا در اتصال به بانک اطلاعاتی "
        textOk:"خروج"
        onOkBtnClicked: {
            Qt.quit()
        }
    }
}
