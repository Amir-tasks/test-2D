import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.3
import QtQuick.Layouts 1.3
import QtCharts 2.15
import Qt.labs.folderlistmodel 2.15
import QtGraphicalEffects 1.15
import "qrc:/Component/Base/"
import "qrc:/"

Item {
    id:addProjectPage

    signal btnSubmitAddProjectClicked(int index)
    signal btnBackClicked()
    signal okBtnClicked()

    Component.onCompleted: {
        listcustomers()
    }

    LayoutMirroring.enabled: true
    LayoutMirroring.childrenInherit: true

    function listcustomers (){
        var res = DatabaseHandler.customerListWithId()
        if(res[0]===-1) {
                       ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۲۸)")
                        return;
        }
        for(var i=0 ; i < res.length ; i++){
            var myArray = res[i].split(";");
            listModelCustomer.insert(i ,{"key": myArray[1], "value":myArray[0]})
        }
    }

    function searchKey(input){
        var resultSerachKey = new Array
        var res = DatabaseHandler.getSearchedCustomerInfo(input)
        if(res[0]===-1) {
                       ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۲۶)")
                        return;
        }
        for(var i=0 ; i < res.length ; i++){
            var myArray = res[i].split(";");
            resultSerachKey[i] = myArray[1]
        }
        return resultSerachKey
    }

    function searchValue(input){
        var resultSerachValue = new Array
        var res = DatabaseHandler.getSearchedCustomerInfo(input)
        if(res[0]===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۲۶)")
        for(var i=0 ; i < res.length ; i++){
            var myArray = res[i].split(";");
            resultSerachValue[i] = myArray[0]
        }
        return resultSerachValue
    }

    Popup{
        id: searchPopup
        width: Screen.width/2
        height: Screen.height/2
        x: Screen.width/4
        y: Screen.height/4
        modal: true

        background: Rectangle{
            color: MyStyle.colorBackground1
            radius: Screen.width*0.00625 //12
        }

        Rectangle{
            id: bgPopup
            anchors.fill: parent
            width: parent.width
            height: parent.width
            color: "transparent"

            Column{
                width: parent.width
                spacing: Screen.height*0.0074 //8
                RowLayout{
                    anchors.right: parent.right
                    layoutDirection: Qt.RightToLeft
                    Layout.alignment: Qt.AlignVCenter
                    height: Screen.height*0.03888 //42
                    spacing: Screen.width*0.00625 //12
                    MyButton{
                        widthButton: parent.height ; heightButton: parent.height
                        Layout.alignment: Qt.AlignVCenter
                        sourceIcon : "qrc:/icons/back.svg"
                        onBtnClicked: searchPopup.close()
                    }
                    Text {
                        text: "جست‌وجوی مشتری"
                        color: MyStyle.colorText
                        font.pointSize: Screen.width*0.00729 //14
                        font.styleName: "Medium"
                        Layout.alignment: Qt.AlignVCenter
                    }
                }

                Row{
                    width: parent.width;
                    height: Screen.height*0.0333 //36
                    anchors.right: parent.right
                    topPadding: Screen.height*0.0074 //8
                    Text {
                        width: parent.width
                        Layout.alignment: Qt.AlignVCenter
                        text: "برای جست‌وجو مشتری عبارت موردنظر را وارد کنید"
                        font.pointSize: Screen.width*0.0052 //10
                        
                        wrapMode : Text.WordWrap
                        color: MyStyle.colorText
                    }
                }

                Rectangle{ //Divider
                    width: parent.width - Screen.width*0.01666 /*-32*/; height: Screen.height*0.000925 + 1 //1
                    color: MyStyle.colorNeutral
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Row{
                    anchors.right: parent.right
                    width: parent.width
                    height: Screen.height*0.05185 //56
                    layoutDirection: Qt.RightToLeft
                    topPadding: Screen.height*0.0074 //8
                    MyTextField{
                        id: textfieldSearch
                        width : bgPopup.width - Screen.width*0.00833 /*-16*/
                        anchors.horizontalCenter: parent.horizontalCenter
                        onTextEdited:{
                            listView.model = searchKey(textfieldSearch.text)
                        }
                    }
                }

                Rectangle{
                    width: bgPopup.width - Screen.width*0.00833 /*-16*/
                    height: bgPopup.height - Screen.height*0.21388  /* - 56 - 1 - 36 - 42 - 8*4 - 8 - 48 - 8*/
                    anchors.horizontalCenter: parent.horizontalCenter
                    radius: Screen.width*0.004166 //8
                    clip: true
                    color: "transparent"

                    ListView{
                        id: listView
                        anchors.fill: parent
                        snapMode: ListView.SnapToItem
                        clip: true

                        ScrollBar.vertical: ScrollBar {
                            id: verticalScrollBar
                            active: pressed || listView.moving
                            orientation: Qt.Vertical
                            opacity: active ? 1:0
                            Behavior on opacity {NumberAnimation {duration: 500}}

                            contentItem: Rectangle {
                                implicitWidth: Screen.width*0.00208 //4
                                radius: Screen.width*0.00104 //2
                                implicitHeight: parent.height
                                color: MyStyle.colorPrimary
                            }
                        }

                        delegate: Rectangle {
                            id: lineRectangle
                            height: Screen.height*0.0444 //48
                            width: listView.width
                            radius: Screen.width*0.004166 //8
                            color: (index & 1)? MyStyle.colorBackground : MyStyle.colorBackgroundTable
                            border.width: (listView.currentIndex === index) ? Screen.width*0.00104 /*2*/ : 0
                            border.color: (listView.currentIndex === index) ? MyStyle.colorPrimary : "transparent"
                            Text {
                                id: textField
                                anchors.centerIn: parent
                                color: listView.currentIndex === index ? MyStyle.colorPrimary : MyStyle.colorText
                                font.styleName: (listView.currentIndex === index) ? "Medium" : "Regular"
                                font.pixelSize: (listView.currentIndex === index) ? Screen.height*0.01481 /*16*/ : Screen.height*0.01296 //14
                                horizontalAlignment : Text.AlignHCenter
                                text: searchKey(textfieldSearch.text)[index]
                            }
                            MouseArea{
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    listView.currentIndex = index
                                }
                            }
                        }
                    }
                }
                MyButton{
                    widthButton : parent.width - Screen.width*0.00833 //16
                    heightButton : Screen.height*0.0444 //48
                    anchors.horizontalCenter: parent.horizontalCenter
                    textButton : "ثبت"
                    onBtnClicked : {
                        comboboxCustomer.currentIndex = comboboxCustomer.indexOfValue(searchValue(textfieldSearch.text)[listView.currentIndex])
                        searchPopup.close()
                    }
                }
            }
        }
    }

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
                onBtnClicked:{
                    btnBackClicked()
                }
            }

            Text {
                Layout.alignment: Qt.AlignVCenter
                anchors.left: bgBack.right; anchors.leftMargin: Screen.width*0.0125 //24
                text: "افزودن پروژه"
                font.pointSize: Screen.height*0.01481 //16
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
                text: "برای افزودن پروژه جدید فیلدهای زیر را پر کنید"
                font.pointSize: Screen.width*0.0052 //10
                wrapMode : Text.WordWrap
                color: MyStyle.colorText
            }
        }

        Rectangle{ //Divider
            width: parent.width - Screen.width*0.01666 /*-32*/
            height: 1 + Screen.height*0.000925 //1
            color: MyStyle.colorNeutral
            anchors.horizontalCenter: parent.horizontalCenter

        }

        RowLayout{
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
                    text: "نام پروژه"
                    font.pointSize: Screen.width*0.00729 //14
                    
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4
                color: "transparent"
                MyTextField{
                    id :  addProjectNameProject
                    maximumLength:50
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
            id : customerId
            anchors.left: parent.left
            width: parent.width/2
            height: Screen.height*0.05925 //64
            spacing: Screen.width*0.01666 //32
            Rectangle{
                width: parent.width/4
                color: "transparent"
                Text {
                    anchors{
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: Screen.width*0.00833 //16
                    }
                    text: "نام مشتری"
                    font.pointSize: Screen.width*0.00729 //14
                    
                    color: MyStyle.colorText
                }
            }

            Rectangle{
                width: parent.width*3/4 - Screen.width*0.0218 //42
                color: "transparent"
                MyComboBox{
                    id: comboboxCustomer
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
                        id: listModelCustomer
                    }
                }

                MyButton{
                    widthButton : Screen.height*0.0444 //48
                    heightButton : Screen.height*0.0444 //48
                    anchors{
                        verticalCenter: parent.verticalCenter
                    }
                    sourceIcon : "qrc:/icons/search.svg"
                    onBtnClicked :{
                        searchPopup.open()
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
            textButton : "افزودن"
            anchors.verticalCenter: parent.verticalCenter
            onBtnClicked : {
                if( addProjectNameProject.text === "" || comboboxCustomer.currentIndex === -1 ){
                    ArmanClass.showAlertPopup("لطفا اطلاعات را کامل وارد کنید.")
                }
                else
                {
                        let pid=DatabaseHandler.insertProjectWithid(addProjectNameProject.text , uid , comboboxCustomer.currentValue)
                        if(pid===-2) ArmanClass.showAlertPopup("نام پروژه نمی تواند تکراری باشد!")
                        else if(pid===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۰۳)")
                        else{
                            ArmanClass.notify("Success","پروژه جدید با موفقیت اضافه شد.")
                            btnSubmitAddProjectClicked(pid)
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
            borderColorButton: "red"
            widthBorderButton:Screen.width*0.00104 //2
            hoverColorBorderButton : MyStyle.colorErorrLight
            hoverColorTextButton: MyStyle.colorErorrLight
            hoverColorBgButton: "transparent"
            onBtnClicked: btnBackClicked()
        }
    }
}

