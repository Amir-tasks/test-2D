import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.3
import QtQuick.Controls.Material 2.3
import QtQuick.Layouts 1.3
import QtCharts 2.15
import Qt.labs.folderlistmodel 2.15
import QtGraphicalEffects 1.15
import "qrc:/Component/Base/"
import "qrc:/"

Item {
    id:addCustomerPage

    signal btnSubmitAddCustomerClicked()
    signal btnBackClicked()

    FontLoader {id: shabnamFontRegular; source: "qrc:/Font/Shabnam-Regular.ttf"}
    FontLoader {id: shabnamFontMedium; source: "qrc:/Font/Shabnam-Medium.ttf"}

    LayoutMirroring.enabled: true
    LayoutMirroring.childrenInherit: true

    Column{
        width: parent.width; height: parent.height
        topPadding: 36
        spacing: 16

        RowLayout{
            width: parent.width; height: 64
            anchors.left: parent.left

            MyButton{
                id :bgBack
                widthButton: parent.height-16 ; heightButton: parent.height-16
                Layout.alignment: Qt.AlignVCenter
                sourceIcon : "\ue5c8"
                onBtnClicked: btnBackClicked()
            }

            Text {
                Layout.alignment: Qt.AlignVCenter
                anchors.left: bgBack.right; anchors.leftMargin: 24
                text: "افزودن مشتری"
                font.pointSize: 16
                font.family: shabnamFontMedium.name
                color: MyStyle.colorText
            }
        }

        RowLayout{
            width: parent.width; height: subtitle.height
            anchors.left: parent.left
            Text {
                id: subtitle
                width: parent.width
                Layout.alignment: Qt.AlignVCenter
                text: "برای افزودن مشتری جدید فیلدهای زیر را پر کنید"
                font.pointSize: 10
                font.family: shabnamFontRegular.name
                wrapMode : Text.WordWrap
                color: MyStyle.colorText
            }
        }

        Rectangle{ //Divider
            width: parent.width-32; height: 1
            color: MyStyle.colorNeutral
            anchors.horizontalCenter: parent.horizontalCenter
        }

        RowLayout{
            anchors.left: parent.left
            width: parent.width/2

            Rectangle{
                width: parent.width/4; height: 64
                color: "transparent"
                Text {
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: 16
                    }
                    text: "نام و نام‌خانوادگی"
                    font.pointSize: 14
                    font.family: shabnamFontRegular.name
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4; height: 64
                color: "transparent"
                MyTextField{
                    placeholderText: "علی آقایی"
                    height: 48
                    width: parent.width-24
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: 16
                    }
                    focus: true
                }
            }
        }

        RowLayout{
            anchors.left: parent.left
            width: parent.width/2

            Rectangle{
                width: parent.width/4; height: 64
                color: "transparent"
                Text {
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: 16
                    }
                    text: "نام شرکت(سامان)"
                    font.pointSize: 14
                    font.family: shabnamFontRegular.name
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4; height: 64
                color: "transparent"
                MyTextField{
                    placeholderText: "آرمان موج"
                    height: 48
                    width: parent.width-24
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: 16
                    }
                    focus: true
                }
            }
        }

        RowLayout{
            anchors.left: parent.left
            width: parent.width/2

            Rectangle{
                width: parent.width/4; height: 64
                color: "transparent"
                Text {
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: 16
                    }
                    text: "شماره تماس"
                    font.pointSize: 14
                    font.family: shabnamFontRegular.name
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4; height: 64
                color: "transparent"
                MyTextField{
                    placeholderText: "021-55123456"
                    height: 48
                    width: parent.width-24
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: 16
                    }
                    focus: true
                }
            }
        }
    }

    Row{
        layoutDirection: Qt.RightToLeft
        width: parent.width; height: 64
        spacing: 24
        anchors{
            bottom: parent.bottom
            bottomMargin: 24
        }
        leftPadding: 24

        MyButton{
            widthButton : 56*3
            heightButton : 56
            textButton : "افزودن"
            anchors.verticalCenter: parent.verticalCenter
            //            onBtnClicked:
        }

        MyButton{
            widthButton : 56*3
            heightButton : 56
            textButton : "لغو"
            anchors.verticalCenter: parent.verticalCenter
            colorTextButton: MyStyle.colorErorr
            bgColorButton: "transparent"
            borderColorButton: MyStyle.colorErorr
            widthBorderButton: 2
            hoverColorBorderButton : MyStyle.colorErorrLight
            hoverColorTextButton: MyStyle.colorErorrLight
            hoverColorBgButton: "transparent"
            onBtnClicked: btnBackClicked()
        }
    }
}
