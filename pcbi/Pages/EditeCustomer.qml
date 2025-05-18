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
    id:editeCustomerPage
    property int cid
    property int uid
    property int customer_id
    property var customer
    signal btnEditeCustomerClicked()
    signal btnBackClicked()

    LayoutMirroring.enabled: true
    LayoutMirroring.childrenInherit: true

    Column{
        width: parent.width; height: parent.height
        topPadding: Screen.height*0.0333 //36
        spacing: Screen.height*0.01481 //16

        RowLayout{
            width: parent.width; height: Screen.height*0.05925 //64
            anchors.left: parent.left

            MyButton{
                id :bgBack
                widthButton: parent.height - Screen.height*0.01481 //16
                heightButton: parent.height - Screen.height*0.01481 //16
                Layout.alignment: Qt.AlignVCenter
                sourceIcon : "qrc:/icons/back.svg"
                onBtnClicked: btnBackClicked()
            }

            Text {
                Layout.alignment: Qt.AlignVCenter
                anchors.left: bgBack.right; anchors.leftMargin: Screen.width*0.0125 //24
                text: "ویرایش مشتری"
                font.pointSize: Screen.width*0.00833 //16
                font.styleName: "Medium"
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
                text: "برای ویرایش مشتری فیلدهای زیر را تغییر دهید"
                font.pointSize: Screen.width*0.0052 //10
                
                wrapMode : Text.WordWrap
                color: MyStyle.colorText
            }
        }

        Rectangle{ //Divider
            width: parent.width - Screen.width*0.01666 //32
            height: 1 + Screen.height*0.000925 //1
            color: MyStyle.colorNeutral
            anchors.horizontalCenter: parent.horizontalCenter
        }

        RowLayout{
            anchors.left: parent.left
            width: parent.width/2

            Rectangle{
                width: parent.width/4
                height: Screen.height*0.05925 //64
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
                height: Screen.height*0.05925 //64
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
                    currentIndex:
                        if (customer["firstName"] === "−−−") 1
                        else if (customer["company"] === "−−−") 0
                    model: ListModel {
                        ListElement { key: "حقیقی"; value: 1 }
                        ListElement { key: "حقوقی"; value: 2 }
                    }
                }
            }
        }

        RowLayout{
            anchors.left: parent.left
            width: parent.width/2
            visible: (comboboxCustomer.currentText === "حقیقی" ) ? true : false

            Rectangle{
                width: parent.width/4
                height: Screen.height*0.05925 //64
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
                height: Screen.height*0.05925 //64
                color: "transparent"
                MyTextField{
                    id :fName
                    maximumLength:50
                    height: Screen.height*0.0444 //48
                    width: parent.width - Screen.width*0.0125 //24
                    text: customer["firstName"]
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
            anchors.left: parent.left
            width: parent.width/2
            visible: (comboboxCustomer.currentText === "حقیقی" ) ? true : false
            Rectangle{
                width: parent.width/4
                height: Screen.height*0.05925 //64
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
                width: parent.width*3/4; height: Screen.height*0.05925 //64
                color: "transparent"
                MyTextField{
                    id :lName
                    maximumLength:50
                    height: Screen.height*0.0444 //48
                    width: parent.width - Screen.width*0.0125 //24
                    text: customer["lastName"]
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                }
            }
        }

        RowLayout{
            anchors.left: parent.left
            width: parent.width/2
            visible: (comboboxCustomer.currentText === "حقوقی" ) ? true : false
            Rectangle{
                width: parent.width/4; height: Screen.height*0.05925 //64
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
                width: parent.width*3/4; height: Screen.height*0.05925 //64
                color: "transparent"
                MyTextField{
                    id: companyName
                    maximumLength:50
                    height: Screen.height*0.0444 //48
                    width: parent.width - Screen.width*0.0125 //24
                    text: customer["company"]
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                }
            }
        }

        RowLayout{
            anchors.left: parent.left
            width: parent.width/2
            visible: (comboboxCustomer.currentText === "حقوقی" ) ? true : false
            Rectangle{
                width: parent.width/4; height: Screen.height*0.05925 //64
                color: "transparent"
                Text {
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                    text: "کد اقتصادی"
                    font.pointSize: Screen.width*0.00729 //14
                    
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4; height: Screen.height*0.05925 //64
                color: "transparent"
                MyTextField{
                    id : economicId
                    maximumLength:12
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    height: Screen.height*0.0444 //48
                    width: parent.width-Screen.width*0.0125 //24
                    text: customer["economicId"]
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                }
            }
        }


        RowLayout{
            anchors.left: parent.left
            width: parent.width/2

            Rectangle{
                width: parent.width/4; height: Screen.height*0.05925 //64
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
                width: parent.width*3/4; height: Screen.height*0.05925 //64
                color: "transparent"
                MyTextField{
                    id: editeCustomerPhoneText
                    inputMethodHints: Qt.ImhFormattedNumbersOnly
                    maximumLength:15
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    text: parseInt(customer["phone"])
                    height: Screen.height*0.0444 //48
                    width: parent.width-Screen.width*0.0125 //24
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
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
            bottomMargin: Screen.height*0.02222 //24
        }
        leftPadding: Screen.width*0.0125 //24

        MyButton{
            widthButton : Screen.width*0.0875 //56*3
            heightButton : Screen.height*0.05185 //56
            textButton : "ویرایش"
            anchors.verticalCenter: parent.verticalCenter
            onBtnClicked: {
                if(comboboxCustomer.currentText === "حقیقی"){
                    if(lName.text === "" || fName.text=== ""  ||  editeCustomerPhoneText.text === "" )
                        ArmanClass.showAlertPopup("لطفا اطلاعات را کامل وارد کنید.")                    
                    else
                    {
                        let errorcode=DatabaseHandler.updateCustomer(fName.text , lName.text , "---" , "---" , editeCustomerPhoneText.text , "", 1,cid)
                        if(errorcode===-2) ArmanClass.showAlertPopup("این مشتری قبلا ثبت گردیده است!")
                        else if(errorcode===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۰۵)")
                        else{
                            ArmanClass.notify("Success","مشتری با موفقیت ویرایش شد.")
                            btnBackClicked()
                        }
                    }
                }
                else if(economicId.text === "" || companyName.text === ""  ||  editeCustomerPhoneText.text === "" )
                                ArmanClass.showAlertPopup("لطفا اطلاعات را کامل وارد کنید.")
                else if(economicId.length!==12)
                                ArmanClass.showAlertPopup("کد اقتصادی باید ۱۲ رقمی باشد.")
                else{
                            let errorcode=DatabaseHandler.updateCustomer("−−−" , "−−−" , companyName.text,economicId.text ,editeCustomerPhoneText.text,"" , 2,cid)
                            if(errorcode===-2) ArmanClass.showAlertPopup("این مشتری قبلا ثبت گردیده است!")
                            else if(errorcode===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۰۶)")
                            else{
                                ArmanClass.notify("Success","مشتری با موفقیت ویرایش شد.")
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
            onBtnClicked: {
                btnBackClicked()
            }
        }
    }
}
