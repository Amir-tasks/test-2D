import QtQuick 2.9
import QtQuick.Controls 2.5
import QtQuick.Window 2.3
import "qrc:/"
import "qrc:/Component/Combination"
import "qrc:/Component/Base"

Item {
    id:masterPage
    readonly property int access_dashboard_view: 0

    anchors.fill: parent
    signal btnProjectClicked(int index)
    signal logout()
    property int projectindex
    property int uid
    property int access
    property string username
    property string rolename
    property string help_file_path:"file:///usr/share/amf/pcbi/p10x/"+ArmanClass.getPname().toLowerCase()+"/"+ArmanClass.getPname().toLowerCase()+".pdf"
    signal btnCalibrationClicked
    property string projectName: (ArmanClass.getPname() === "") ? "P103" : ArmanClass.getPname()

    Component.onCompleted: {

        CCUHandler.initializeAll();
        RealtimeImageProvider.initializeAll();
    }

    Connections {
        target: CCUHandler
        function onSignalInitiallizeDone() {
            if (projectName !== "OD") {
                ArmanClass.notify("success", "سامانه های حرکتی آماده می باشند")
            }
        }
    }

    AboutWindow{
        id: aboutWindow
    }

    StackView{
        id:stackView
        height: parent.height; width: parent.width*0.925

        anchors{
            left: parent.left
        }
        initialItem:dashboardPage
    }


    AlertPopupWithAction{
        id: popupAlertExit
        anchors.centerIn: masterPage
        height: Screen.height/6
        modal: true
        focus: true
        textAlert: "آیا میخواهید نرم افزار بسته شود؟"
        onOkBtnClicked: Qt.quit()
    }

    AlertPopupWithAction{
        id: popupAlertLogout
        anchors.centerIn: masterPage
        height: Screen.height/6
        modal: true
        focus: true
        textAlert: "آیا میخواهید از سامانه خارج شوید؟"
        onOkBtnClicked: logout()
    }

    PopupSearch{
        id: idPopupSearch
    }

    Popup{
        id : powerPopup
        x: Screen.width - navigationDrawer.width - powerPopup.width - Screen.width*0.004166 //8
        y: Screen.height - powerPopup.height - Screen.height*0.0074 //8
        width: Screen.width*0.12
        height: columnPowerPopup.height + Screen.height*0.02222 //24
        modal: true
        background: Rectangle{
            color: MyStyle.colorBackground1
            radius: Screen.width*0.00625 //12
        }

        Column{
            id : columnPowerPopup
            width: parent.width
            spacing: Screen.height*0.0037 //4

            Rectangle{
                id: bgLogOutBtn
                width: parent.width
                height: Screen.height*0.0444 //48
                color: "transparent"
                radius: Screen.width*0.004166 //8
                Row{
                    anchors.fill: parent
                    layoutDirection: Qt.RightToLeft
                    padding: Screen.width*0.004166 //8
                    spacing: Screen.width*0.004166 //8
                    MyIcon {
                        id: iconLogOutBtn
                        sourceIcon: "qrc:/icons/signout.svg"
                        anchors.verticalCenter: parent.verticalCenter
                        colorIcon: MyStyle.colorText
                    }
                    Text {
                        id: textLogOutBtn
                        text: " خروج از سامانه(Logout)"
                        anchors.verticalCenter: parent.verticalCenter
                        
                        font.pixelSize: Screen.width*0.00833 //16
                        color: MyStyle.colorText
                    }
                }
                MouseArea{
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: {
                        bgLogOutBtn.color = MyStyle.colorPrimary
                        iconLogOutBtn.colorIcon = MyStyle.colorBackground
                        textLogOutBtn.color = MyStyle.colorBackground
                    }
                    onExited: {
                        bgLogOutBtn.color = "transparent"
                        iconLogOutBtn.colorIcon = MyStyle.colorText
                        textLogOutBtn.color = MyStyle.colorText
                    }
//                    onClicked: logout()
                    onClicked: popupAlertLogout.open()
                }
            }

            Rectangle{//Divider
                width: parent.width - Screen.width*0.00833 //16
                height: 1 + Screen.height*0.000925 //1
                color: MyStyle.colorPrimaryLight
                opacity: 0.2
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Rectangle{
                id: bgRestartBtn
                width: parent.width
                height: Screen.height*0.0444 //48
                color: "transparent"
                radius: Screen.width*0.004166 //8
                Row{
                    anchors.fill: parent
                    layoutDirection: Qt.RightToLeft
                    padding: Screen.width*0.004166 //8
                    spacing: Screen.width*0.004166 //8
                    MyIcon {
                        id: iconRestartBtn
                        sourceIcon: "qrc:/icons/power.svg"
                        anchors.verticalCenter: parent.verticalCenter
                        colorIcon: MyStyle.colorText
                    }
                    Text {
                        id: textRestartBtn
                        text: "بستن نرم افزار(Exit)"
                        anchors.verticalCenter: parent.verticalCenter
                        
                        font.pixelSize: Screen.width*0.00833 //16
                        color: MyStyle.colorText
                    }
                }
                MouseArea{
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: {
                        bgRestartBtn.color = MyStyle.colorPrimary
                        iconRestartBtn.colorIcon = MyStyle.colorBackground
                        textRestartBtn.color = MyStyle.colorBackground
                    }
                    onExited: {
                        bgRestartBtn.color = "transparent"
                        iconRestartBtn.colorIcon = MyStyle.colorText
                        textRestartBtn.color = MyStyle.colorText
                    }
                    onClicked: popupAlertExit.open()
                }
            }
        }
    }

    NavigationDrawer{
        id: navigationDrawer
        x : parent.width*0.925 + Screen.width*0.02083 //40
        width: ((Screen.width)*0.075) - Screen.width*0.02083 /*40*/
        height: (Screen.height)
        access:masterPage.access
        username:masterPage.username
        rolename:masterPage.rolename
        onBtnBackClicked: logout()
        onBtnDashboardClicked: stackView.replace(dashboardPage)
        onBtnProjectClicked: stackView.replace(listProjectPage)
        onBtnCustomerClicked: stackView.replace(listCustomerPage)
        onBtnUserClicked: stackView.replace(listUserPage)
        onBtnSettingClicked: stackView.replace(settingPage)
        onBtnSearchClicked: stackView.replace(searchPage)
        onBtnAboutClicked: aboutWindow.open()
        onBtnHelpClicked: Qt.openUrlExternally(help_file_path)
        onBtnPowerClicked: powerPopup.open()
    }
    Component{
        id: dashboardPage
        Dashboard{
            isvisible:(access>>masterPage.access_dashboard_view)%2
            access:masterPage.access
            onBtnResumeShootingClicked: btnProjectClicked(index)
            onBtnGalleryClicked: stackView.replace(galleryPage,{"projectId": projectId, "projectName":projectName, "projectCurrentPage" : 1})
        }
    }

    Component{
        id: listProjectPage
        ListProject{
            onBtnAddProjectClicked: stackView.replace(addProjectPage,{"uid":uid})
            onBtnEditeProjectClicked: stackView.replace(editeProjectPage,{"project":project,"pid":index,"uid":uid , "customer_id" : customer_id})
            onBtnShootingClicked: btnProjectClicked(index)
            onBtnExportClicked: ArmanClass.openQFileDialog()
            onBtnGalleryClicked: stackView.replace(galleryPage,{"projectId": projectId, "projectName":projectName , "projectCurrentPage" : projectCurrentPage})
            access: masterPage.access
        }
    }
    Component{
        id:listUserPage
        ListUser{
            onBtnAddUserClicked: stackView.replace(addUserPage)
            onBtnEditeUserClicked: stackView.replace(editeUserPage,{"user":user,"uid":index})
            access: masterPage.access
        }
    }

    Component{
        id: listCustomerPage
        ListCustomer{
            onBtnAddCustomerClicked: stackView.replace(addCustomerPage)
            onBtnEditeCustomerClicked: stackView.replace(editeCustomerPage,{"customer":customer,"cid":index,"uid":uid})
            access: masterPage.access
        }
    }

    Component{
        id: addCustomerPage
        AddCustomer{
            onBtnBackClicked: stackView.replace(listCustomerPage)
        }
    }

    Component{
        id: addProjectPage
        AddProject{
            onBtnBackClicked: stackView.replace(listProjectPage)
            onBtnSubmitAddProjectClicked:{
                stackView.replace(listProjectPage)
                btnProjectClicked(index)
            }
        }
    }

    Component{
        id: addUserPage
        AddUser{
            onBtnBackClicked: stackView.replace(listUserPage)
        }
    }

    Component{
        id: editeCustomerPage
        EditeCustomer{
            onBtnBackClicked: stackView.replace(listCustomerPage)
        }
    }

    Component{
        id:editeProjectPage
        EditeProject{
            onBtnBackClicked: stackView.replace(listProjectPage)
        }
    }

    Component{
        id:editeUserPage
        EditeUser{
            onBtnBackClicked: stackView.replace(listUserPage)
        }
    }

    Component{
        id:searchPage
        SearchGallery{
        }
    }

    Component{
        id:settingPage
        Setting{
            onBtnCalibrationClicked: masterPage.btnCalibrationClicked()
            access: masterPage.access
        }
    }

    Component{
        id:galleryPage
        Gallery{
            onBtnBackClicked: stackView.replace(listProjectPage,{"currentPage":projectCurrentPage})
        }
    }
}
