import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.12
import QtQuick.Controls.Material 2.3
import QtQuick.Layouts 1.3
import Qt.labs.folderlistmodel 2.15
import QtGraphicalEffects 1.15
import QtQuick.Controls 1.4 as C1
import "qrc:/"
import "qrc:/Component/Base"

Popup{
    id: item
    property int index
    property var role
    signal btnBackClicked()

    readonly property int access_dashboard_view: 0
    readonly property int access_user_view: 1
    readonly property int access_user_add: 2
    readonly property int access_user_edit: 3
    readonly property int access_user_del: 4
    readonly property int access_project_view: 5
    readonly property int access_project_add: 6
    readonly property int access_project_edit: 7
    readonly property int access_project_del: 8
    readonly property int access_customer_view: 9
    readonly property int access_customer_add: 10
    readonly property int access_customer_edit: 11
    readonly property int access_customer_del: 12
    readonly property int access_settings_view: 13
    readonly property int access_roles: 14
    readonly property int access_calibration: 15
    readonly property int access_log: 16
    readonly property int access_camera: 17
    readonly property int access_project_gallery: 18
    readonly property int access_project_imaging: 19

    anchors.centerIn: parent
    focus: true
    modal: true
    height: idColumn.height+2*item.padding
    width: parent.width/1.8
    closePolicy: Popup.NoAutoClose
    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }

    Column{
        id: idColumn
        spacing: Screen.height*0.0111 //12
        width: parent.width
        Row{
            width: parent.width
            layoutDirection: Qt.RightToLeft
            spacing: Screen.width*0.00625 //12
            MyButton{
                id:btnBack
                widthButton: parent.height
                heightButton: parent.height
                anchors.verticalCenter: parent.verticalCenter
                sourceIcon: "qrc:/icons/back.svg"
                onBtnClicked: {
                    btnBackClicked()
                }
            }
            Text{
                text: "ویرایش نقش"
                color: MyStyle.colorText
                anchors.verticalCenter: parent.verticalCenter
                font.pointSize: Screen.width*0.00833 //16
                font.styleName: "Medium"
            }
        }
        Rectangle{//Divider
            width: parent.width
            height: 1 + Screen.height*0.000925 //1
            color: MyStyle.colorPrimary
        }
        Row{
            width: parent.width
            layoutDirection: Qt.RightToLeft
            spacing: Screen.width*0.004166 //8
            Text {
                width: Screen.width*0.0625 //120
                text: "نام نقش :"
                font.pointSize: Screen.width*0.00625 //12
                color: MyStyle.colorText
                anchors.verticalCenter: parent.verticalCenter
            }
            MyTextField{
                id: rolename
                text:role["name"]
                width: Screen.width*0.10833 //208
                height: Screen.height*0.037 /*40*/
                anchors.verticalCenter: parent.verticalCenter
            }
        }
//        Text {
//            width: Screen.width*0.08333 //160
//            text: "دسترسی ها :"
//            font.pointSize: Screen.width*0.00625 //12
//            color: MyStyle.colorText
//            anchors.right: parent.right
//        }
        Row{
            layoutDirection: Qt.RightToLeft
            anchors.right: parent.right
            CheckBox{
                id:checkbox_dashboard_view
                checked: (parseInt(role["access"])>>access_dashboard_view)%2==1
            }
            Text {
                width: Screen.width*0.08333 //160
                text: "مشاهده صفحه داشبورد"
                font.pointSize: Screen.width*0.00625 //12
                color: MyStyle.colorText
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        Row{
            width: parent.width
            layoutDirection: Qt.RightToLeft
            Column{
                width: parent.width/4
                spacing: Screen.height*0.0074 //8

                Text {
                    width: Screen.width*0.08333 //160
                    text: "کاربران"
                    font.pointSize: Screen.width*0.00625 //12
                    font.styleName: "Medium"
                    color: MyStyle.colorText
                    anchors.right: parent.right
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_user_view
                        checked: (parseInt(role["access"])>>access_user_view)%2==1
                        onCheckedChanged:if(!checked){
                                             checkbox_user_add.checked=false
                                             checkbox_user_edit.checked=false
                                             checkbox_user_del.checked=false
                                         }
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "مشاهده صفحه کاربر"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_user_add
                        checked: (parseInt(role["access"])>>access_user_add)%2==1
                        enabled: checkbox_user_view.checked
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "افزودن کاربر"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_user_edit
                        checked: (parseInt(role["access"])>>access_user_edit)%2==1
                        enabled: checkbox_user_view.checked
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "ویرایش کاربر"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_user_del
                        checked: (parseInt(role["access"])>>access_user_del)%2==1
                        enabled: checkbox_user_view.checked
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "حذف کاربر"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
            Column{
                width: parent.width/4
                spacing: Screen.height*0.0074 //8
                Text {
                    width: Screen.width*0.08333 //160
                    text: "پروژه"
                    font.pointSize: Screen.width*0.00625 //12
                    font.styleName: "Medium"
                    color: MyStyle.colorText
                    anchors.right: parent.right
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_project_view
                        checked: (parseInt(role["access"])>>access_project_view)%2==1
                        onCheckedChanged:if(!checked){
                                             checkbox_project_add.checked=false
                                             checkbox_project_edit.checked=false
                                             checkbox_project_del.checked=false
                                         }
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "مشاهده صفحه پروژه‌ها"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_project_add
                        checked: (parseInt(role["access"])>>access_project_add)%2==1
                        enabled: checkbox_project_view.checked
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "افزودن پروژه"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_project_edit
                        checked: (parseInt(role["access"])>>access_project_edit)%2==1
                        enabled: checkbox_project_view.checked
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "ویرایش پروژه"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_project_del
                        checked: (parseInt(role["access"])>>access_project_del)%2==1
                        enabled: checkbox_project_view.checked
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "حذف پروژه"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_project_gallery
                        enabled: checkbox_project_view.checked
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "گالری"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_project_imaging
                        enabled: checkbox_project_view.checked
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "عکسبرداری"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
            Column{
                width: parent.width/4
                spacing: Screen.height*0.0074 //8
                Text {
                    width: Screen.width*0.08333 //160
                    text: "مشتری"
                    font.pointSize: Screen.width*0.00625 //12
                    font.styleName: "Medium"
                    color: MyStyle.colorText
                    anchors.right: parent.right
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_customer_view
                        checked: (parseInt(role["access"])>>access_customer_view)%2==1
                        onCheckedChanged:if(!checked){
                                             checkbox_customer_add.checked=false
                                             checkbox_customer_edit.checked=false
                                             checkbox_customer_del.checked=false
                                         }
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "مشاهده صفحه مشتری‌ها"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_customer_add
                        checked: (parseInt(role["access"])>>access_customer_add)%2==1
                        enabled: checkbox_customer_view.checked
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "افزودن مشتری"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_customer_edit
                        checked: (parseInt(role["access"])>>access_customer_edit)%2==1
                        enabled: checkbox_customer_view.checked
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "ویرایش مشتری"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_customer_del
                        checked: (parseInt(role["access"])>>access_customer_del)%2==1
                        enabled: checkbox_customer_view.checked
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "حذف مشتری"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
            Column{
                width: parent.width/4
                spacing: Screen.height*0.0074 //8
                Text {
                    width: Screen.width*0.08333 //160
                    text: "تنظیمات"
                    font.pointSize: Screen.width*0.00625 //12
                    font.styleName: "Medium"
                    color: MyStyle.colorText
                    anchors.right: parent.right
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_settings
                        checked: (parseInt(role["access"])>>access_settings_view)%2==1
                        onCheckedChanged:if(!checked){
                                             checkbox_roles.checked=false
                                             checkbox_calibration.checked=false
                                             checkbox_log.checked=false
                                             checkbox_camera.checked=false
                                         }
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "مشاهده صفحه تنظیمات"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_roles
                        checked: (parseInt(role["access"])>>access_roles)%2==1
                        enabled: checkbox_settings.checked
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "مشاهده و ویرایش نقش ها"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_calibration
                        checked: (parseInt(role["access"])>>access_calibration)%2==1
                        enabled: checkbox_settings.checked
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "کالیبریشن"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_log
                        checked: (parseInt(role["access"])>>access_log)%2==1
                        enabled: checkbox_settings.checked
                    }
                    Text {
                        width:  Screen.width*0.08333 //160
                        text: "بروزرسانی و خروجی لاگ‌ها"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                        id:checkbox_camera
                        checked: (parseInt(role["access"])>>access_camera)%2==1
                        enabled: checkbox_settings.checked
                    }
                    Text {
                        width:  Screen.width*0.08333 //160
                        text: "تنظیمات دوربین و عکسبرداری"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }
        MyButton{
            widthButton: parent.width
            heightButton: Screen.height*0.0444 //48
            textButton : "ویرایش"
            onBtnClicked:{
                if(rolename.text === "" )
                    ArmanClass.showAlertPopup("لطفا اطلاعات را کامل وارد کنید.")
               else{
                    let access=(+checkbox_dashboard_view.checked<<access_dashboard_view)+(+checkbox_user_view.checked<<access_user_view)+
                               (+checkbox_user_add.checked<<access_user_add)+(+checkbox_user_edit.checked<<access_user_edit)+
                               (+checkbox_user_del.checked<<access_user_del)+(+checkbox_project_view.checked<<access_project_view)+
                               (+checkbox_project_add.checked<<access_project_add)+(+checkbox_project_edit.checked<<access_project_edit)+
                               (+checkbox_project_del.checked<<access_project_del)+(+checkbox_customer_view.checked<<access_customer_view)+
                               (+checkbox_customer_add.checked<<access_customer_add)+(+checkbox_customer_edit.checked<<access_customer_edit)+
                               (+checkbox_customer_del.checked<<access_customer_del)+(+checkbox_settings.checked<<access_settings_view)+
                               (+checkbox_roles.checked<<access_roles)+(+checkbox_calibration.checked<<access_calibration)+
                               (+checkbox_log.checked<<access_log)+(+checkbox_camera.checked<<access_camera)+
                        (+checkbox_project_gallery.checked<<access_project_gallery)+(+checkbox_project_imaging.checked<<access_project_imaging)
                    let errorcode=DatabaseHandler.updateRole(rolename.text,access,index)
                    if(errorcode===-2) ArmanClass.showAlertPopup("نام نقش نمی تواند تکراری باشد!")
                    else if(errorcode===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۸)")
                    else {
                        ArmanClass.notify("Success","نقش با موفقیت ویرایش شد.")
                        btnBackClicked()
                    }
                }
            }
        }
    }
}


