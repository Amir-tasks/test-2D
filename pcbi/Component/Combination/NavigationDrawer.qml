import QtQuick 2.9
import QtCharts 2.3
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtQuick.Window 2.15
import QtGraphicalEffects 1.15
import "qrc:/"
import "qrc:/Component/Base"

Item {
    readonly property int access_dashboard_view: 0
    readonly property int access_user_view: 1
    readonly property int access_project_view: 5
    readonly property int access_customer_view: 9
    readonly property int access_settings_view: 13
    property string username
    property string rolename

    property int access
    property var activeBtn: [
	(access>>access_dashboard_view)%2  ,
	(access>>access_project_view)%2 ,
        (access>>access_customer_view)%2 ,
	(access>>access_user_view)%2 ,
	(access>>access_settings_view)%2
]

    signal btnBackClicked()
    signal btnPowerClicked()
    signal btnDashboardClicked()
    signal btnProjectClicked()
    signal btnCustomerClicked()
    signal btnUserClicked()
    signal btnSearchClicked()
    signal btnSettingClicked()
    signal btnAboutClicked()
    signal btnHelpClicked()

    width: ((Screen.width)*0.075) - Screen.width*0.020833
    height: (Screen.height)

    Rectangle{
        id: bgNavigationDrawer
        width: ((Screen.width)*0.075) - Screen.width*0.020833
        height: (Screen.height)
        color: MyStyle.colorBackground
        radius:  Screen.width*0.00208
        state: "dashboard"

        Column {
            width: parent.width
            spacing: Screen.height*0.01851 //20
            id: column
            Component.onCompleted: {
                for (var item in children)
                    children[item].anchors.horizontalCenter = column.horizontalCenter;
            }

            Rectangle{
                id: bgLogo
                width: parent.width ; height: parent.width
                color:"transparent"
                Image {
                    width: ((Screen.width)*0.075) - 2*Screen.width*0.020833 /*-80*/
                    fillMode: Image.PreserveAspectFit
                    source: "qrc:/Images/logo.png"
                    anchors.horizontalCenter: bgLogo.horizontalCenter
                    anchors.verticalCenter: bgLogo.verticalCenter
                }
            }

            ButtonVertical{
                id: bgDashboard
                widthButton: Screen.width*0.04 //parent.width-24
                heightButton: Screen.width*0.04 //parent.width-24
                sourceIcon: "qrc:/icons/dashboard.svg"
                textButton: "داشبورد"
                visible:activeBtn[0]
                ToolTip.text: "کوچک‌نمایی"
                bgColorButton : MyStyle.colorPrimary
                hoverColorBgButton : MyStyle.colorPrimaryLight
                onBtnClicked: {
                    bgNavigationDrawer.state = "dashboard"
                    btnDashboardClicked()
                }
            }

            ButtonVertical{
                id: bgProject
                widthButton: Screen.width*0.04 //parent.width-24
                heightButton: Screen.width*0.04 //parent.width-24
                sourceIcon: "qrc:/icons/project.svg"
                textButton: "پروژه‌ها"
                visible:activeBtn[1]
                bgColorButton : MyStyle.colorPrimary
                hoverColorBgButton : MyStyle.colorPrimaryLight
                onBtnClicked: {
                    bgNavigationDrawer.state = "project"
                    btnProjectClicked()
                }
            }

            ButtonVertical{
                id: bgCustomer
                widthButton: Screen.width*0.04 //parent.width-24
                heightButton: Screen.width*0.04 //parent.width-24
                sourceIcon: "qrc:/icons/customer.svg"
                textButton: "مشتری‌ها"
                visible:activeBtn[2]
                bgColorButton : MyStyle.colorPrimary
                hoverColorBgButton : MyStyle.colorPrimaryLight
                onBtnClicked: {
                    bgNavigationDrawer.state = "customer"
                    btnCustomerClicked()
                }
            }

            ButtonVertical{
                id: bgUser
//                visible : DatabaseHandler.checkAdminRole()
                widthButton: Screen.width*0.04 //parent.width-24
                heightButton: Screen.width*0.04 //parent.width-24
                sourceIcon: "qrc:/icons/user.svg"
                textButton: "کاربرها"
                visible:activeBtn[3]

                bgColorButton : MyStyle.colorPrimary
                hoverColorBgButton : MyStyle.colorPrimaryLight
                onBtnClicked: {
                    bgNavigationDrawer.state = "user"
                    btnUserClicked()
                }
            }

            ButtonVertical{
                id: bgSetting
                widthButton: Screen.width*0.04 //parent.width-24
                heightButton: Screen.width*0.04 //parent.width-24
                sourceIcon: "qrc:/icons/settings.svg"
                textButton: "تنظیمات"
                visible:activeBtn[4]
                bgColorButton : MyStyle.colorPrimary
                hoverColorBgButton : MyStyle.colorPrimaryLight
                onBtnClicked: {
                    bgNavigationDrawer.state = "setting"
                    btnSettingClicked()
                    RealtimeImageProvider.setCalibrationMode(false)
                }
            }

            ButtonVertical{
                id: bgSearch
                widthButton: Screen.width*0.04 //parent.width-24
                heightButton: Screen.width*0.04 //parent.width-24
                sourceIcon: "qrc:/icons/search.svg"
                textButton: "جستجو"
                visible:activeBtn[4]
                bgColorButton : MyStyle.colorPrimary
                hoverColorBgButton : MyStyle.colorPrimaryLight
                onBtnClicked: {
                    bgNavigationDrawer.state = "search"
                    btnSearchClicked()
                }
            }

            ButtonVertical{
                id: bgHelp
                widthButton: Screen.width*0.04 //parent.width-24
                heightButton: Screen.width*0.04 //parent.width-24
                sourceIcon: "qrc:/icons/help.svg"
                textButton: "راهنما"
                bgColorButton : MyStyle.colorPrimary
                hoverColorBgButton : MyStyle.colorPrimaryLight
                onBtnClicked: {
                    bgNavigationDrawer.state = "help"
                    btnHelpClicked()
                }
            }

            ButtonVertical{
                id: bgAbout
                widthButton: Screen.width*0.04 //parent.width-24
                heightButton: Screen.width*0.04 //parent.width-24
                sourceIcon: "qrc:/icons/about.svg"
                textButton: "درباره ..."
                bgColorButton : MyStyle.colorPrimary
                hoverColorBgButton : MyStyle.colorPrimaryLight
                onBtnClicked: {
                    bgNavigationDrawer.state = "about"
                    btnAboutClicked()
                }
            }

        }

        Column{
            width: parent.width
            spacing: Screen.width*0.003
            anchors.bottom: parent.bottom;
            anchors.bottomMargin: Screen.height*0.08
            Image {
                id: iconButton
                width: Screen.width*0.02
                height: width
                anchors.horizontalCenter: parent.horizontalCenter
                source: "qrc:/icons/user1.svg"
            }

            Text {
                id: textBtn
                text: username+" : "+rolename
                anchors.horizontalCenter: parent.horizontalCenter
                font.pixelSize: Screen.width*0.006
                color: MyStyle.colorText
            }
        }

        ButtonVertical{
            id: bgPower
            widthButton: Screen.width*0.04
            heightButton: Screen.width*0.04
            sourceIcon: "qrc:/icons/power.svg"
            bgColorButton : MyStyle.colorPrimary
            hoverColorBgButton : MyStyle.colorPrimaryLight
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom;
            anchors.bottomMargin: Screen.height*0.01
            onBtnClicked: {
                btnPowerClicked()
                bgPower.state = "default"
            }
        }

        states: [
            State {
                name: "dashboard"
                PropertyChanges { target: bgDashboard; state: "clicked" }
                PropertyChanges { target: bgAbout; state: "default" }
                PropertyChanges { target: bgHelp; state: "default" }

                PropertyChanges { target: bgCustomer; state: "default" }
                PropertyChanges { target: bgProject; state: "default" }
                PropertyChanges { target: bgSetting; state: "default" }
                PropertyChanges { target: bgUser; state: "default" }
                PropertyChanges { target: bgSearch; state: "default" }
            },
            State {
                name: "project"
                PropertyChanges { target: bgProject; state: "clicked" }
                PropertyChanges { target: bgAbout; state: "default" }
                PropertyChanges { target: bgHelp; state: "default" }

                PropertyChanges { target: bgCustomer; state: "default" }
                PropertyChanges { target: bgDashboard; state: "default" }
                PropertyChanges { target: bgSetting; state: "default" }
                PropertyChanges { target: bgUser; state: "default" }
                PropertyChanges { target: bgSearch; state: "default" }
            },
            State {
                name: "customer"
                PropertyChanges { target: bgCustomer; state: "clicked" }
                PropertyChanges { target: bgAbout; state: "default" }
                PropertyChanges { target: bgHelp; state: "default" }

                PropertyChanges { target: bgProject; state: "default" }
                PropertyChanges { target: bgDashboard; state: "default" }
                PropertyChanges { target: bgSetting; state: "default" }
                PropertyChanges { target: bgUser; state: "default" }
                PropertyChanges { target: bgSearch; state: "default" }
            },
            State {
                name: "user"
                PropertyChanges { target: bgUser; state: "clicked" }
                PropertyChanges { target: bgAbout; state: "default" }
                PropertyChanges { target: bgHelp; state: "default" }

                PropertyChanges { target: bgCustomer; state: "default" }
                PropertyChanges { target: bgProject; state: "default" }
                PropertyChanges { target: bgDashboard; state: "default" }
                PropertyChanges { target: bgSetting; state: "default" }
                PropertyChanges { target: bgSearch; state: "default" }
            },
            State {
                name: "setting"
                PropertyChanges { target: bgSetting; state: "clicked" }
                PropertyChanges { target: bgAbout; state: "default" }
                PropertyChanges { target: bgHelp; state: "default" }

                PropertyChanges { target: bgUser; state: "default" }
                PropertyChanges { target: bgCustomer; state: "default" }
                PropertyChanges { target: bgProject; state: "default" }
                PropertyChanges { target: bgDashboard; state: "default" }
                PropertyChanges { target: bgSearch; state: "default" }
            },
            State {
                name: "search"
                PropertyChanges { target: bgSetting; state: "default" }
                PropertyChanges { target: bgAbout; state: "default" }
                PropertyChanges { target: bgHelp; state: "default" }

                PropertyChanges { target: bgUser; state: "default" }
                PropertyChanges { target: bgCustomer; state: "default" }
                PropertyChanges { target: bgProject; state: "default" }
                PropertyChanges { target: bgDashboard; state: "default" }
                PropertyChanges { target: bgSearch; state: "clicked" }
            },
            State {
                name: "about"
                PropertyChanges { target: bgHelp; state: "default" }
                PropertyChanges { target: bgAbout; state: "clicked" }
                PropertyChanges { target: bgSetting; state: "default" }
                PropertyChanges { target: bgUser; state: "default" }
                PropertyChanges { target: bgCustomer; state: "default" }
                PropertyChanges { target: bgProject; state: "default" }
                PropertyChanges { target: bgDashboard; state: "default" }
                PropertyChanges { target: bgSearch; state: "default" }
            },
            State {
                name: "help"
                PropertyChanges { target: bgHelp; state: "clicked" }
                PropertyChanges { target: bgAbout; state: "default" }
                PropertyChanges { target: bgSetting; state: "default" }
                PropertyChanges { target: bgUser; state: "default" }
                PropertyChanges { target: bgCustomer; state: "default" }
                PropertyChanges { target: bgProject; state: "default" }
                PropertyChanges { target: bgDashboard; state: "default" }
                PropertyChanges { target: bgSearch; state: "default" }
            }        ]

    }
}
