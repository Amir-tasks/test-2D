import QtQuick 2.9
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

    LayoutMirroring.enabled: true

    LayoutMirroring.childrenInherit: true

    Column{
        width: parent.width; height: parent.height
        topPadding: Screen.height*0.0333 //36
        spacing:  Screen.width*0.00833 //16

        RowLayout{
            width: parent.width; height: Screen.height*0.05925 //64
            anchors.left: parent.left

            MyButton{
                id :bgBack
                widthButton: parent.height - Screen.height*0.01481 /*16*/ ; heightButton: parent.height - Screen.height*0.01481 //16
                Layout.alignment: Qt.AlignVCenter
                sourceIcon : "qrc:/icons/back.svg"
                onBtnClicked: btnBackClicked()
            }

            Text {
                Layout.alignment: Qt.AlignVCenter
                anchors.left: bgBack.right; anchors.leftMargin:  Screen.width*0.0125 //24
                text: "افزودن مشتری"
                font.pointSize: Screen.width*0.00833 //16
                font.styleName: "Medium"
                color: MyStyle.colorText
            }


        }

        RowLayout{
            width: parent.width; height: parent.height*0.0175 //subtitle.height = 19
            anchors.left: parent.left
            Text {
                id: subtitle
                width: parent.width
                Layout.alignment: Qt.AlignVCenter
                text: "برای افزودن مشتری جدید فیلدهای زیر را پر کنید، لطفا برای وارد نمودن ورودیهای عددی کیبورد را در حالت انگلیسی قرار دهید"
                font.pointSize: Screen.width*0.0052 //10
                
                wrapMode : Text.WordWrap
                color: MyStyle.colorText
            }
        }

        Rectangle{ //Divider
            width: parent.width - Screen.width*0.01666 /*32*/; height: 1 + Screen.height*0.000925 //1
            color: MyStyle.colorNeutral
            anchors.horizontalCenter: parent.horizontalCenter
        }

        RowLayout{
            id : customerId
            anchors.left: parent.left
            width: parent.width/2
            height: Screen.height*0.05925 //64

            Rectangle{
                width: parent.width/4
                color: "transparent"
                Text {
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                    text: "نوع مشتری"
                    font.pointSize: Screen.width*0.00729 //14
                    
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4
                color: "transparent"
                MyComboBox{
                    id: comboboxCustomer
                    height: Screen.height*0.0444 //48
                    width: parent.width - Screen.width*0.0125 //24
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }

                    font.pointSize: Screen.width*0.00625 //12
                    
                    textRole: "key"
                    valueRole: "value"
                    model: ListModel {
                        ListElement { key: "حقیقی"; value: 1 }
                        ListElement { key: "حقوقی"; value: 2 }
                    }
                }
            }
        }

        RowLayout{
            id : nameId
            anchors.left: parent.left
            width: parent.width/2
            height: Screen.height*0.05925 //64
            visible: (comboboxCustomer.currentText === "حقیقی" ) ? true : false

            Rectangle{
                width: parent.width/4
                color: "transparent"
                Text {
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                    text: "نام"
                    font.pointSize: Screen.width*0.00729 //14
                    
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4
                color: "transparent"
                MyTextField{
                    id :fName
                    maximumLength:50
                    height: Screen.height*0.0444 //48
                    width: parent.width - Screen.width*0.0125 //24
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                    focus: true
                }
            }
        }

        RowLayout{
            id : lastNameId
            anchors.left: parent.left
            width: parent.width/2
            height: Screen.height*0.05925 //64
            visible: (comboboxCustomer.currentText === "حقیقی" ) ? true : false
            Rectangle{
                width: parent.width/4
                color: "transparent"
                Text {
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                    text: "نام خانوادگی"
                    font.pointSize: Screen.width*0.00729 //14
                    
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4
                color: "transparent"
                MyTextField{
                    id :lName
                    maximumLength:50
                    height: Screen.height*0.0444 //48
                    width: parent.width - Screen.width*0.0125 //24
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                }
            }
        }

        RowLayout{
            id : companyNameId
            anchors.left: parent.left
            width: parent.width/2
            height: Screen.height*0.05925 //64
            visible: (comboboxCustomer.currentText === "حقوقی" ) ? true : false
            Rectangle{
                width: parent.width/4
                color: "transparent"
                Text {
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                    text: "نام شرکت"
                    font.pointSize: Screen.width*0.00729 //14
                    
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4
                color: "transparent"
                MyTextField{
                    id: companyName
                    maximumLength:50
                    height: Screen.height*0.0444 //48
                    width: parent.width - Screen.width*0.0125 //24
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                }
            }
        }

        RowLayout{
            id : economicIdRow
            anchors.left: parent.left
            width: parent.width/2
            height: Screen.height*0.05925 //64
            visible: (comboboxCustomer.currentText === "حقوقی" ) ? true : false
            Rectangle{
                width: parent.width/4
                color: "transparent"
                Text {
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                    text: "کد اقتصادی(عدد ۱۲ رقمی)"
                    font.pointSize: Screen.width*0.00729 //14
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4
                color: "transparent"
                MyTextField{
                    id : economicId
                    maximumLength:12
                    validator: RegExpValidator { regExp: /[0-9]+/ }

                    height: Screen.height*0.0444 //48
                    width: parent.width - Screen.width*0.0125 //24
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                }
            }
        }

        RowLayout{
            id : phoneNumberId
            anchors.left: parent.left
            width: parent.width/2
            height: Screen.height*0.05925 //64
            Rectangle{
                width: parent.width/4
                color: "transparent"
                Text {
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                    text: "شماره تماس"
                    font.pointSize: Screen.width*0.00729 //14
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4
                color: "transparent"
                MyTextField{
                    id: phone
                    inputMethodHints: Qt.ImhFormattedNumbersOnly
                    maximumLength:15
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    height: Screen.height*0.0444 //48
                    width: parent.width - Screen.width*0.0125 //24
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                    focus: true
                }
            }
        }
    }


    Row{
        layoutDirection: Qt.RightToLeft
        width: parent.width; height: Screen.height*0.05925 //64
        spacing: Screen.width*0.0125 //24
        anchors{
            bottom: parent.bottom
            bottomMargin:Screen.height*0.02222 //24
        }
        leftPadding: Screen.width*0.0125 //24

        MyButton{
            widthButton : Screen.width*0.0875 //56*3
            heightButton : Screen.height*0.05185 //56
            textButton : "افزودن"
            anchors.verticalCenter: parent.verticalCenter
            onBtnClicked: {
                if(comboboxCustomer.currentText === "حقیقی"){
                    if(lName.text === "" || fName.text=== ""  ||  phone.text === ""   )
                            ArmanClass.showAlertPopup("لطفا اطلاعات را کامل وارد کنید.")
                    else
                    {
                            let errorcode=DatabaseHandler.insertCustomer(fName.text , lName.text, "−−−" , "−−−" , "" , phone.text ,  1)
                            if(errorcode===-2) ArmanClass.showAlertPopup("این مشتری قبلا ثبت گردیده است!")
                            else if(errorcode===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۰۱)")
                            else {
                                ArmanClass.notify("Success","مشتری جدید با موفقیت اضافه شد.")
                                btnBackClicked()
                            }
                        }
                    }
                else if(economicId.text === "" || companyName.text === ""  ||  phone.text === "" )
                                ArmanClass.showAlertPopup("لطفا اطلاعات را کامل وارد کنید.")
                else if(economicId.length!==12)
                                ArmanClass.showAlertPopup("کد اقتصادی باید ۱۲ رقمی باشد.")
                else{
                            let errorcode=DatabaseHandler.insertCustomer("−−−" , "−−−" , companyName.text , economicId.text , "" , phone.text , 2)
                            if(errorcode===-2) ArmanClass.showAlertPopup("این مشتری قبلا ثبت گردیده است!")
                            else if(errorcode===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۰۲)")
                            else {
                                ArmanClass.notify("Success","مشتری جدید با موفقیت اضافه شد.")
                                btnBackClicked()
                            }
                    }
                }
            }

        MyButton{
            widthButton : Screen.width*0.0875 //56*3
            heightButton : Screen.height*0.05185 //56
            textButton : "لغو"
            anchors.verticalCenter: parent.verticalCenter
            colorTextButton: MyStyle.colorErorr
            bgColorButton: "transparent"
            borderColorButton: MyStyle.colorErorr
            widthBorderButton: Screen.width*0.00104 //2
            hoverColorBorderButton : MyStyle.colorErorrLight
            hoverColorTextButton: MyStyle.colorErorrLight
            hoverColorBgButton: "transparent"
            onBtnClicked: btnBackClicked()


        }
    }
}
