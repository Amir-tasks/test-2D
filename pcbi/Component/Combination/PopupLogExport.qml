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
    id: popup
    property int project_id
    property var devices
    property string destination
    property int status :0
    property var free
    /*
        mStatus have tree valid  value to qml
       0 -> this value show initial state of  popup and in qml
       1 -> this value show Copying mode and in this Case We can't Select another USB storage
       2 -> this value show Copy progress compeleted and in Component of popup Select Devise need to initialization
       3 -> this value show usb rejected  on copy progress and we should show Copy Stoped to user and close the popup
    */
    function reset(){

        copyButton.visible = false
        progressBar.visible = false
        devicNameText.text = ""
        deviceModeltext.text = "دستگاهی انتخاب نشده است"
        deviceFreeSpaceText.text = ""
        cancleExitButton.textButton = "انصراف"
        bilbilak.color = MyStyle.colorPrimary

        updatelist()

    }

    function innerReset(){

        FileManager.resetProgress()
        copyButton.visible = true
        FileManager.resetProgress()
        bilbilak.color=MyStyle.colorPrimary
    }

    function updatelist(){
        devices = DeviceHandler.getAllDevices()

        list.clear()
        for(var d in devices){
            let data = JSON.parse(devices[d]);
            list.append(data)
        }
    }

    anchors.centerIn: parent
    focus: true
    modal: true
    height: parent.height/2
    width: parent.width/2
    closePolicy: Popup.NoAutoClose
    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }
    Column{
        spacing: Screen.height*0.00925 //10
        anchors.fill: parent

        Rectangle{
            height: parent.height /2
            width : parent.width
            color: MyStyle.colorBackground1
            Rectangle{

                id:bgTable
                LayoutMirroring.enabled: true
                LayoutMirroring.childrenInherit: true
                width: parent.width
                height: (42 * devices.length + Screen.height*0.037 /*40*/ > parent.height) ? ( parent.height):(42 * devices.length + Screen.height*0.037 /*40*/)
                color: MyStyle.colorBackground1
                C1.TableView {
                    id:table
                    anchors.fill: parent
                    frameVisible: false
                    rowDelegate: Rectangle {
                        height: Screen.height*0.037 /*40*/
                        color:
                            if (MyStyle.colorStyle === "1" || MyStyle.colorStyle === "2") model.index % 2 == 0 ? MyStyle.colorBackground : MyStyle.colorBackgroundTable
                            else if (MyStyle.colorStyle === "3" || MyStyle.colorStyle === "4") model.index % 2 == 0 ? "white" : MyStyle.colorBackgroundTable
                        Rectangle{
                            height: 1 + Screen.height*0.000925 //1
                            opacity: 1
                            color: "transparent"
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: parent.width
                        }
                    }

                    itemDelegate: Item {
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.verticalCenter: parent.verticalCenter
                            text: styleData.value
                            font.pixelSize: Screen.width*0.00729 //14
                            color: MyStyle.colorText
                        }
                    }

                    LayoutMirroring.enabled: true
                    model : ListModel{
                        id:list

                    }




                    Component.onCompleted: {
                        updatelist()
                    }


                    Connections {
                        target: DeviceHandler
                        onSignalUpdate: function(type, message) {
                            updatelist()
                        }
                    }


                    contentHeader : Component{
                        Column{
                            width: parent.width
                            Rectangle{
                                width: parent.width
                                height: Screen.height*0.037 /*40*/
                                Row{
                                    anchors.fill: parent
                                    Rectangle{
                                        width: Screen.width*0.04166 //80
                                        height: Screen.height*0.037 /*40*/
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "ردیف"
                                            color: MyStyle.colorText
                                        }
                                    }

                                    Rectangle{
                                        width: [bgTable.width-Screen.width*0.04166 /*80*/]/4
                                        height: Screen.height*0.037 /*40*/
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "مدل‌دستگاه"
                                            color: MyStyle.colorText
                                        }
                                        Rectangle{//Divider
                                            width: 1 + Screen.width*0.00052 /*1*/
                                            height: parent.height-Screen.height*0.01481 //16
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            color: "transparent"
                                        }
                                    }

                                    Rectangle{
                                        width: [bgTable.width-Screen.width*0.04166 /*80*/]/4
                                        height: Screen.height*0.037 /*40*/
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "نام‌دستگاه"
                                            color: MyStyle.colorText
                                        }
                                        Rectangle{
                                            width:  1 + Screen.width*0.00052 /*1*/ ; height: parent.height-Screen.height*0.01481 //16
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            color: "gray"
                                        }
                                    }

                                    Rectangle{
                                        width: [bgTable.width-Screen.width*0.04166 /*80*/]/4
                                        height: Screen.height*0.037 /*40*/
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "فضای‌خالی دستگاه "
                                            color: MyStyle.colorText
                                        }
                                        Rectangle{
                                            width:  1 + Screen.width*0.00052 /*1*/ ; height: parent.height-Screen.height*0.01481 //16
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            color: "gray"
                                        }
                                    }

                                    Rectangle{
                                        width: [bgTable.width-Screen.width*0.04166 /*80*/]/4
                                        height: Screen.height*0.037 /*40*/
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "عملیات"
                                            color: MyStyle.colorText
                                        }
                                        Rectangle{//Divider
                                            width:  1 + Screen.width*0.00052 /*1*/ ; height: parent.height-Screen.height*0.01481 //16
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            color: "gray"
                                        }
                                    }

                                }
                            }
                            Rectangle{
                                width: parent.width
                                color: "gray"
                                height: Screen.height*0.00185 //2
                            }
                        }
                    }

                    C1.TableViewColumn{
                        id : devicetable

                        horizontalAlignment: Text.AlignHCenter
                        role: "number"
                        title: "ردیف"
                        width : Screen.width*0.04166 /*80*/
                        delegate: Rectangle {
                            implicitHeight: Screen.height*0.07407 //80
                            implicitWidth: Screen.width*0.02083 //40
                            color: "transparent"
                            Text {
                                text: model.index +1
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.verticalCenter: parent.verticalCenter
                                font.pointSize: Screen.width*0.004166 //8
                                color: MyStyle.colorText
                            }
                        }
                    }

                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "device_name"
                        title: "مدل‌دستگاه"
                        width : [bgTable.width-Screen.width*0.04166 /*80*/]/4

                    }

                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "partition_name"
                        title: "عنوان‌دستگاه"
                        width : [bgTable.width-Screen.width*0.04166 /*80*/]/4


                    }

                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "total"
                        title: "فضای‌خالی‌دستگاه"
                        width : [bgTable.width-Screen.width*0.04166 /*80*/]/4

                    }


                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        title: "عملیات"

                        width : [bgTable.width-Screen.width*0.04166 /*80*/]/4
                        delegate: Rectangle {
                            implicitHeight: Screen.height*0.037 /*40*/
                            implicitWidth: Screen.width*0.02083 //40
                            color: "transparent"
                            Row{
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.horizontalCenter: parent.horizontalCenter
                                MyButton{
                                    id : selectButton
                                    textButton: "انتخاب"
                                    widthButton: Screen.width*0.04166 /*80*/
                                    heightButton: Screen.height*0.02222 //24
                                    bgColorButton : MyStyle.colorPrimary
                                    fontPointSize: Screen.width*0.00625 //12
                                    onBtnClicked: {
                                        if(popup.status === 1){
                                            ArmanClass.notify("Warning" , "تا پایان انتقال این عملیات امکان‌پذیر نیست")
                                        }
                                        else{
                                            progressBar.visible = false
                                            deviceModeltext.text ="مدل‌دستگاه  :   " +  list.get(styleData.row).device_name
                                            devicNameText.text ="نام‌دستگاه  :  " +  list.get(styleData.row).partition_name
                                            deviceFreeSpaceText.text =  "فضای‌خالی دستگاه  :  " +list.get(styleData.row).free
                                            destination =   list.get(styleData.row).mount_point
                                            copyButton.visible = true
                                            FileManager.resetProgress()
                                            popup.innerReset()
                                            free = list.get(styleData.row).free
                                        }
                                    }
                                }


                            }
                        }
                    }
                }
            }
        }
        Row{
            layoutDirection: Qt.LeftToRight
            height: (31 *parent.height )/98
            width : parent.width
            spacing: Screen.width*0.00781 //15
            Rectangle{
                height: parent.height
                width:parent.width/2 -Screen.width*0.00260 //5
                color: "transparent"
                Column{
                    width: parent.width
                    anchors.centerIn: parent
                    Text {
                        id : devicNameText
                        color: MyStyle.colorText
                        font.pointSize: Screen.width*0.00729 //14
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                    Text {
                        id : deviceModeltext
                        text:"دستگاهی انتخاب نشده است"
                        color: MyStyle.colorText
                        font.pointSize: Screen.width*0.00729 //14
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                    Text {
                        id : deviceFreeSpaceText
                        color: MyStyle.colorText
                        font.pointSize: Screen.width*0.00729 //14
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                }
            }
            Rectangle{
                height: parent.height
                width:parent.width/2 -Screen.width*0.00260 //5
                color: "transparent"
                Column{
                    width: parent.width
                    anchors.centerIn: parent
                    Text {
                        text:"حجم لاگ"
                        color: MyStyle.colorText
                        font.pointSize: Screen.width*0.00729 //14
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                    Text {
                        text:  ArmanClass.getLogSize()
                        color: MyStyle.colorText
                        font.pointSize: Screen.width*0.00729 //14
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                }
            }
        }




        Row{

            height: parent.height /36
            width: parent.width

            ProgressBar {
                id : progressBar
                visible: false
                padding: Screen.width*0.00104 //2
                height: parent.height
                width: parent.width
                from: FileManager.minimum
                to: FileManager.maximum
                value: FileManager.progress

                background: Rectangle {
                    color: MyStyle.colorBackgroundTable
                    radius: height/2
                }


                contentItem: Item {
                    Rectangle {
                        id : bilbilak
                        width: progressBar.visualPosition * parent.width
                        height: parent.height
                        color: MyStyle.colorPrimary
                        radius : height/2
                    }
                }
            }
        }

        Row{
            spacing: Screen.width*0.0052 //10
            width: parent.width
            height: parent.height/8
            Connections{
                target: FileManager
                function onStatusChanged (){
                    popup.status =FileManager.status
                    if(popup.status === 0)
                    {

                    }
                    else if(popup.status ===2 ){
                        if(ArmanClass.urlExistance(destination))
                        {
                            cancleExitButton.textButton = "خروج"
                            ArmanClass.notify("Success" , 'عملیات‌کپی با موفقیت انجام شد')
                            bilbilak.color = "green"
                        }
                    }
//                   else if(popup.status ===3){
                    else{
                        cancleExitButton.textButton = "خروج"
                        ArmanClass.notify("Warning" , 'عملیات انتقال به مشکل خورد')
                        bilbilak.color = "red"
                    }
                }
                function onRuntimeError (type,message){
                    ArmanClass.notify(type, message)
            }
            }
            MyButton{
                id : cancleExitButton
                widthButton : parent.width / 12
                heightButton : Screen.height*0.0444 //48
                textButton : "انصراف"
                onBtnClicked: {
                    if (popup.status === 1){
                        ArmanClass.notify("Warning" , "در زمان انتقال امکان این  امر وجود ندارد")

                    }
                    else{
                        //list.clear()
                        popup.close()
                    }
                }
            }

            MyButton{
                id : copyButton
                widthButton : parent.width /12
                heightButton : Screen.height*0.0444 //48
                textButton : "کپی"
                onBtnClicked: {
                    var amount = ArmanClass.getLogSize()
                    var freeStr = free
                    if (FileManager.amountValidation(amount , freeStr)===false){

                        ArmanClass.notify("Warning" ,'ظرفیت‌خالی‌دستگاه کافی نیست')
                    }
                    if(ArmanClass.urlExistance(destination)===true && FileManager.amountValidation(amount , freeStr)===true) {

                        progressBar.visible = true
                        status = 1
                        FileManager.logFilescopy( destination)
                    }
                    if (ArmanClass.urlExistance(destination)===false) {
                        ArmanClass.notify("Warning" , 'از اتصال حافظه‌جانبی اطمینان حاصل کنید')
                    }
                }
            }
        }


    }
}


