import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.15
import QtQuick.Controls.Universal 2.3
import "./Component/Base"
import "./Pages"
import "./"

Window {
    id:mainWindow
    width: Screen.width
    height: Screen.height
    visible: true
    visibility: "FullScreen"
    title: qsTr("ArmanMoj")
    flags: Qt.FramelessWindowHint | Qt.Window
    property string projectName: (ArmanClass.getPname() === "") ? "P103" : ArmanClass.getPname()
    Universal.theme:
        if (MyStyle.colorStyle === "1" || MyStyle.colorStyle === "2") Universal.Dark
        else if(MyStyle.colorStyle === "3" || MyStyle.colorStyle === "4") Universal.Light
    color: MyStyle.colorBackground1
    onClosing : function(){
        // stop x
        GCUHandler.stop()
        console.log("******************* closing application ********************")
    }

    Connections {
        target: ArmanClass
        onNotify: notify(type,message)
        onShowLoadingPopup: showLoadingPopup(message)
        onHideLoadingPopup: hideLoadingPopup()
        onShowImagePopup: showImagePopup(source, titlePopup)
//        onShowHelpPopup: showHelpPopup(message, titleHelp)
        onShowAlertPopup: showAlertPopup(message)
    }


    StackView{
        id:stackView
        anchors.fill: parent
        initialItem:login
    }

    property Popup loadingPopup : null
    function showLoadingPopup(message) {
        loadingPopup = popupLoading.createObject(mainWindow,{'visible':true})
        loadingPopup.textAlert = message
    }

    function hideLoadingPopup(){
        loadingPopup.destroy()
    }

    property Popup imagePopup : null
    function showImagePopup(source , titlePopup){
        imagePopup = popupImage.createObject(mainWindow,{'visible':true})
        imagePopup.sourceImage = source
        imagePopup.titlePopup = titlePopup
        imagePopup.initiallize()
    }

    property Popup alertPopup : null
    function showAlertPopup(message) {
        alertPopup = popupAlert.createObject(mainWindow,{'visible':true})
        alertPopup.textAlert = message
    }


    property Rectangle notifItem : null;
    property var notifList:[]

    function notify(type, s) {

        for (var i = 0; i < notifList.length; i++){
            if(notifList[i].visible === false) {
                notifList[i].destroy ()
                notifList.splice(i,1)
            }
        }

        let existMessage = false

        for(i = 0; i < notifList.length; i++)
        {
            // check whether if the message is showed before or not
            if(notifList[i].messageType === type && notifList[i].text === s)
            {
                existMessage = true
                break
            }
        }

        if(existMessage)
            return


        for (i = 0; i < notifList.length; i++){
            notifList[i].y=notifList[i].y+notifList[0].height+4;
        }

        notifItem=notif.createObject(mainWindow,{'visible':true})
        notifItem.text=s
        notifItem.messageType=type
        notifList.push(notifItem)
    }

    Component{
        id: popupImage
        ImagePopup{
            width: Screen.height/1.5 + Screen.height*0.09259 /*100*/
            height: Screen.height/1.5 + Screen.height*0.06296 //68
            anchors.centerIn: parent
            sourceImage: "qrc:/Images/close.png"
            titlePopup : "عنوان عکس"
        }
    }

    Component{
        id: popupAlert
        AlertPopup{
            height: Screen.height/6
            anchors.centerIn: parent
            textAlert: "لطفا اطلاعات را کامل وارد کنید."
        }
    }

    Component{
        id: popupLoading
        LoadingPopup{
            height: Screen.height/4
            anchors.centerIn: parent
            textAlert: "لطفا صبر کنید !"
        }
    }

    Component{
        id:notif
        Rectangle{
            id:notifmess
            property string text
            property string messageType : "Success"
            visible: false
            x:Screen.width*0.0125 //24
            y:Screen.height*0.02222 //24
            width: textNotif.width + Screen.width*0.01875//36
            height: Screen.height*0.05925 //64
            opacity: 0.95
            color: MyStyle.colorBackground
            border.width: Screen.width*0.00104 //2
            border.color:
                if ( messageType === "Success" ) MyStyle.colorSuccess
                else if ( messageType === "Error" ) MyStyle.colorErorr
                else if ( messageType === "Warning" ) MyStyle.colorWarning
                else if ( messageType === "Info" ) MyStyle.colorInfo
            radius: Screen.width*0.004166 //8
            Row{
                id: textNotif
                anchors.centerIn: parent
                height: parent.height
                spacing: Screen.width*0.00625 //12
                Text {
                    text: notifmess.text
                    color: MyStyle.colorText
                    anchors.verticalCenter: parent.verticalCenter
                }
                MyIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    colorIcon:
                        if ( messageType === "Success" ) MyStyle.colorSuccess
                        else if ( messageType === "Error" ) MyStyle.colorErorr
                        else if ( messageType === "Warning" ) MyStyle.colorWarning
                        else if ( messageType === "Info" ) MyStyle.colorInfo
                    sourceIcon:
                        if ( messageType === "Success" ) "qrc:/icons/check-circle.svg"
                        else if ( messageType === "Error" ) "qrc:/icons/error-circle.svg"
                        else if ( messageType === "Warning" ) "qrc:/icons/alert-triangle.svg"
                        else if ( messageType === "Info" ) "qrc:/icons/info.svg"
                }
            }
            Timer {
                id: timer
                interval: 3000;
                running: false;
                repeat: false
                onTriggered: {

                    notifmess.visible = false

                }
            }
            onVisibleChanged: {
                if(visible)
                    timer.running = true;
            }
            layer.effect: DropShadow {
                color: "#aa000000"
                radius: Screen.width*0.004166 //8
                samples: 17
                transparentBorder: true
                horizontalOffset: Screen.width*0.00104 //2
                verticalOffset: Screen.height*0.00185 //2
                smooth: true
            }
        }
    }

    Component{
        id: login
        Login{
            onBtnLoginClicked: {
                var rolerecordjson = DatabaseHandler.getOnlineUserAccess()
                if (rolerecordjson === -1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۶۰)")
                else{
                var rolerecord=JSON.parse(rolerecordjson)
                stackView.pop()
                stackView.push(masterPage,{"uid":uid,"username":username,"rolename":rolerecord.Name,"access":rolerecord.Access})
                }
            }
        }
    }

    Component{
        id:masterPage
        MasterPage{
            onBtnProjectClicked: function(index) {
                if (projectName !== "OD"){
                    if(!CCUHandler.isInitiallizeDone())
                    {
                        ArmanClass. notify("Error", "سامانه هنوز آماده حرکت نمی باشد\nلطفا مجددا امتحان فرمایید")
                        return
                    }
                }
                stackView.push((projectName === "OD") ? projectPageOnlyDetector : projectPage,{"projectindex":index,"userid":uid})
            }
            onLogout: stackView.replace(login)
            onBtnCalibrationClicked: {
                stackView.push(calibrationPage)
            }
        }
    }

    Component{
        id: projectPage
        Project{
            onBtnBackClicked: stackView.pop()
        }
    }

    Component{
        id: projectPageOnlyDetector
        ProjectOnlyDetector{
            onBtnBackClicked: stackView.pop()
        }
    }

    Component{
        id:calibrationPage
        Calibration{
            onBtnBackClicked: stackView.pop()
        }
    }
    onActiveChanged: function(){
        // stop x
        GCUHandler.stop()
        console.log("++++++++++ X stopped ++++++++")
    }
}
