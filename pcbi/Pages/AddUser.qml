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
    id:addUserPage
//    property int userRole :0
    signal btnSubmitAddUserClicked()
    signal btnBackClicked()

    Component.onCompleted: {
        listroles()
    }

    function listroles (){
        var res = DatabaseHandler.roleListWithId()
        if(res[0]===-1) {
            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۹)")
            return;
        }
        for(var i=0 ; i < res.length ; i++){
            var myArray = res[i].split(";");
            listModelRole.insert(i ,{"key": myArray[1], "value":myArray[0]})
        }
    }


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
                anchors.left: bgBack.right; anchors.leftMargin: Screen.height*0.0222 //24
                text: "افزودن کاربر"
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
                text: "برای افزودن کاربر جدید فیلدهای زیر را پر کنید"
                font.pointSize: Screen.width*0.0052 //10
                
                wrapMode : Text.WordWrap
                color: MyStyle.colorText
            }
        }

        Rectangle{ //Divider
            width: parent.width - Screen.width*0.01666 //32
            height: Screen.height*0.000925 + 1 //1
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
                        leftMargin: Screen.width*0.0083 //16
                    }
                    text: "نام"
                    font.pointSize: Screen.width*0.007291 //14
                    
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4
                height: Screen.height*0.05925 //64
                color: "transparent"
                MyTextField{
                    id: addUserFNametext
                    maximumLength:50
                    height: Screen.height*0.0444 //48
                    width: parent.width - Screen.width*0.0125 //24
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.0083 //16
                    }
                }
            }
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
                        leftMargin: Screen.width*0.0083 //16
                    }
                    text: " نام‌خانوادگی"
                    font.pointSize: Screen.width*0.007291 //14
                    
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4
                height: Screen.height*0.05925 //64
                color: "transparent"
                MyTextField{
                    id: addUserLNametext
                    maximumLength:50
                    height: Screen.height*0.0444 //48
                    width: parent.width - Screen.width*0.0125 //24
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.0083 //16
                    }

                }
            }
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
                        leftMargin: Screen.width*0.0083 //16
                    }
                    text: "رمز عبور"
                    font.pointSize: Screen.width*0.007291 //14
                    
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4
                height: Screen.height*0.05925 //64
                color: "transparent"
                MyTextField{
                    id: addUserPasswordtext
                    placeholderText: ""
                    height: Screen.height*0.0444 //48
                    width: parent.width - Screen.width*0.0125 //24
                    echoMode: TextInput.Password
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.0083 //16
                    }
                }
            }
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
                        leftMargin: Screen.width*0.0083 //16
                    }
                    text: "تایید رمز عبور"
                    font.pointSize: Screen.width*0.007291 //14
                    
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4
                height: Screen.height*0.05925 //64
                color: "transparent"
                MyTextField{
                    id: addUserConformPasswordtext
                    placeholderText: ""
                    height: Screen.height*0.0444 //48
                    width: parent.width - Screen.width*0.0125 //24
                    echoMode: TextInput.Password
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.0083 //16
                    }
                }
            }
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
                        leftMargin: Screen.width*0.0083 //16
                    }
                    text: "نام کاربری"
                    font.pointSize: Screen.width*0.007291 //14
                    
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4
                height: Screen.height*0.05925 //64
                color: "transparent"
                MyTextField{
                    id: addUserUsernametext
                    placeholderText: ""
                    maximumLength:50
                    height: Screen.height*0.0444 //48
                    width: parent.width - Screen.width*0.0125 //24
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.0083 //16
                    }
                }
            }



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
                        leftMargin: Screen.width*0.0083 //16
                    }
                    text: "نقش‌کاربر"
                    font.pointSize: Screen.width*0.007291 //14
                    
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4 - Screen.width*0.0218 //42
                color: "transparent"
                MyComboBox{
                    id: comboboxRole
                    width: parent.width - Screen.width*0.0125 /*24*/ - Screen.width*0.025 //48
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                    font.pointSize: Screen.width*0.00625 //12

                    textRole: "key"
                    valueRole: "value"
                    model: ListModel {
                        id: listModelRole
                    }
                }
            }

        }
    }

    Row{
        layoutDirection: Qt.RightToLeft
        width: parent.width
        height: Screen.height*0.05925 //64
        spacing: Screen.width*0.0125 //24
        anchors{
            bottom: parent.bottom
            bottomMargin: Screen.height*0.0222 //24
        }
        leftPadding: Screen.width*0.0125 //24

        MyButton{
            widthButton : Screen.width*0.0875 //56*3
            heightButton : Screen.height*0.05185 //56
            textButton : "افزودن"
            anchors.verticalCenter: parent.verticalCenter
            onBtnClicked:{
                if(addUserFNametext.text === "" || addUserLNametext.text  === ""  ||  addUserUsernametext .text === ""   ||
                        addUserPasswordtext.text === "" || addUserConformPasswordtext.text === ""|| comboboxRole.currentIndex === -1)
                    ArmanClass.showAlertPopup("لطفا اطلاعات را کامل وارد کنید.")

                else if( addUserConformPasswordtext.text !== addUserPasswordtext.text )
                    ArmanClass.showAlertPopup("تکرار رمز عبور مطابق با رمز عبور وارد شده نمی باشد")
                else{
                    let errorcode=DatabaseHandler.insertUser(addUserFNametext.text , addUserLNametext.text ,"-110-" ,addUserUsernametext.text ,   addUserPasswordtext.text ,comboboxRole.currentValue)
                    if(errorcode===-2) ArmanClass.showAlertPopup("نام کاربری نمی تواند تکراری باشد!")
                    else if(errorcode===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۰۴)")
                    else{
                        ArmanClass.notify("Success","کاربر جدید با موفقیت اضافه شد.")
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
