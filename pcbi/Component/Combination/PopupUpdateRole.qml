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
    signal btnBackClicked()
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
                text: "افزودن نقش"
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
                width: Screen.width*0.10833 //208
                height: Screen.height*0.037 /*40*/
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        Text {
            width: Screen.width*0.08333 //160
            text: "دسترسی ها :"
            font.pointSize: Screen.width*0.00625 //12
            color: MyStyle.colorText
            anchors.right: parent.right
        }
        Row{
            width: parent.width
            layoutDirection: Qt.RightToLeft
            Column{
                width: parent.width/4
                spacing: Screen.height*0.0074 //8
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox{
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "مشاهده صفحه داشبورد"
                        font.pointSize: Screen.width*0.00625 //12
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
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
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "حذف پروژه"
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
            textButton : "افزودن"
            onBtnClicked:{
                if(rolename.text === "" )
                    ArmanClass.showAlertPopup("لطفا اطلاعات را کامل وارد کنید.")
               else{
                    let errorcode=DatabaseHandler.insertRole(rolename.text,22)
                    if(errorcode===-2) ArmanClass.showAlertPopup("نام نقش نمی تواند تکراری باشد!")
                    else if(errorcode===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۷)")
                    else {
                        ArmanClass.notify("Success","نقش جدید با موفقیت اضافه شد.")
                        btnBackClicked()
                    }
                }
            }
        }
    }
}


