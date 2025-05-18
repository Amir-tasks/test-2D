import QtQuick 2.9
import Qt.labs.folderlistmodel 2.15
import QtGraphicalEffects 1.15
import QtQuick.Controls 1.4 as C1
import QtQuick.Controls 2.5
import QtQuick.Window 2.15
import "qrc:/"
import "../Base"

Popup{
    id: popup
    property int projectId
    property var devices
    property var imagesSelected
    property var imagesSelectedFilename: new Array
    property string destination
    property int status : 0
    property int imagesNumber
    property var imagesSize
    property var free
//    property var listDetailImage : getProjectImageByProjectID()
    property var rootProject : FileHandler.getRootProject()
    property var thumbFormat : FileHandler.getThumbnailFormat()
    property var orgFormat : FileHandler.getOriginalFormat()
    anchors.centerIn: parent
    focus: true
    modal: true
    height: columnContent.height
    width: Screen.width*0.41666 //800
    padding: 0
    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }
    /*
        mStatus have tree valid  value to qml
       0 -> this value show initial state of  popup and in qml
       1 -> this value show Copying mode and in this Case We can't Select another USB storage
       2 -> this value show Copy progress compeleted and in Component of popup Select Devise need to initialization
       3 -> this value show usb rejected  on copy progress and we should show Copy Stoped to user and close the popup
    */
//    function getProjectImageByProjectID(){
//        let projectImages=DatabaseHandler.getProjectImageByProjectID(projectId)
//        if(projectImages[0]===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۳)")
//        else return projectImages
//    }

//    function innerReset(){
//        FileManager.resetProgress()
//        copyButton.visible = true
//        FileManager.resetProgress()
//        bilbilak.color=MyStyle.colorPrimary
//    }

    function loadImages(){
        idDataGallery.clear()
        imagesSelectedFilename= []
        for(let i=0 ; i<imagesSelected.length; i++){
            idDataGallery.append(imagesSelected[i])
            imagesSelectedFilename[i]= imagesSelected[i].filename+orgFormat
        }
        imagesSize= ArmanClass.getFileSizeN(rootProject + projectId + "/org/", imagesSelectedFilename)
        imagesNumber = imagesSelected.length
    }
//
//    function updatelist(){
//        devices = DeviceHandler.getAllDevices()
//        idListDevice.clear()
//        for(var d in devices){
//            let data = JSON.parse(devices[d]);
//            idListDevice.append(data)
//            console.log(data)
//        }
//    }

    ExportFileDialog{
        id : idFileDialog
        visible: false
        onAccepted: {
            destTextfield.text = idFileDialog.fileUrls.toString().slice(7)

        }
    }

//    Component.onCompleted: {
//        updatelist()
//    }
    onClosed: {
        progressBar.visible=false
        destTextfield.text=""
    }
    Connections{
        target: FileManager
        function onStatusChanged (){
            popup.status =FileManager.status
            if(popup.status === 2 ){
                if(ArmanClass.urlExistance(destTextfield.text)){
                    ArmanClass.notify("Success" , 'عملیات ‌کپی با موفقیت انجام شد.')
                    popup.close()
                }
                else
                    ArmanClass.notify("Warning" , 'مسیر مورد نظر وجود ندارد!')
            }
            else
                ArmanClass.notify("Warning" , 'عملیات با مشکل مواجه شد!')
        }
        function onRuntimeError (type,message){
            ArmanClass.notify(type, message)
        }
    }

//    Connections {
//        target: DeviceHandler
//        function onSignalUpdate (type, message) {
//            updatelist()
//        }
//    }

    Column{
        id: columnContent
        width: parent.width
        spacing: Screen.height*0.01481 //16
        padding: Screen.height*0.01481 //16
        Row{
            height: Screen.height*0.0333 //36
            width: parent.width-parent.padding*2
            layoutDirection: Qt.RightToLeft
            spacing: Screen.width*0.00625 //12
            MyButton{
                id :bgBack
                widthButton: parent.height
                heightButton: parent.height
                radiusButton : Screen.width*0.00625 //12
                sourceIcon : "qrc:/icons/back.svg"
                anchors.verticalCenter: parent.verticalCenter
                onBtnClicked: popup.close()
            }
            Text {
                id: idTextTitlePopup
                text: "دریافت خروجی"
                font.pixelSize: Screen.width*0.01041 //20
                font.styleName: "Bold"
                color: MyStyle.colorText
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        Rectangle{
            width: parent.width-parent.padding*2
            height: 1 + Screen.height*0.000925 //1
            color: MyStyle.colorPrimary
        }
        Row{
            width: parent.width-parent.padding*2
            height: Screen.height*0.02222 //24
            Rectangle{
                width: parent.width/2
                height: Screen.height*0.02222 //24
                color: "transparent"
                Text {
                    text: "حجم عکس‌ها : " + imagesSize
                    color: MyStyle.colorText
                    anchors.right: parent.right
                    font.styleName: "Medium"
                }
            }
            Rectangle{
                width: parent.width/2
                height: Screen.height*0.02222 //24
                color: "transparent"
                Text {
                    text: "تعداد عکس‌ها : " + imagesNumber
                    color: MyStyle.colorText
                    anchors.right: parent.right
                    font.styleName: "Medium"
                }
            }
        }
        Rectangle{
            width: parent.width-parent.padding*2
            height: 1 + Screen.height*0.000925 //1
            color: MyStyle.colorPrimary
        }

        Rectangle{
            width: parent.width-parent.padding*2
            height: if(idDataGallery.count/8 <=1){Screen.height*0.1 /*96*/}
                    else if(idDataGallery.count/8 <=2){Screen.height*0.2 /*96*2*/}
                    else {Screen.height*0.3 /*96*3*/}
            color: MyStyle.colorBackground
            GridView {
                id: idGridViewGallery
                width: Screen.width*0.4 //800-32
                height: parent.height
                cellHeight : cellWidth
                cellWidth : width/8
                clip: true
                layoutDirection: Qt.RightToLeft
                model: ListModel {id: idDataGallery}
                delegate: Rectangle{
                    id: idDelegateRectangle
                    width: idGridViewGallery.cellWidth
                    height: idGridViewGallery.cellHeight
                    color: "transparent"
                    Image {
                        id: idImage
                        source: "file://" + rootProject + projectId + "/thumb/" + filename + thumbFormat
                        width: parent.width-Screen.width*0.004166 //8
                        height: parent.height-Screen.height*0.0074 //8
                        anchors.centerIn: parent
                        //------------------------------ Raduis Corner Image ------------------------------//
                        layer.enabled: true
                        layer.effect: OpacityMask {
                            maskSource: Item {
                                width: idImage.width
                                height: idImage.height
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: idImage.width
                                    height: idImage.height
                                    radius: Screen.width*0.004166 //8
                                }
                            }
                        }
                    }
                }
            }
        }

        Row{
            width: parent.width-parent.padding*2
            height: Screen.height*0.05
            layoutDirection: Qt.RightToLeft
            spacing:width*0.01

                Text {
                    text: "آدرس دلخواه تان را برای دریافت خروجی تصاویر انتخاب کنید:"
                    color: MyStyle.colorText
                    anchors.top: parent.top
                    font.styleName: "Medium"
                }

                MyButton{
                    id:selectaddress
                    textButton: "انتخاب آدرس..."
                    anchors.bottom: parent.bottom
                    widthButton: parent.width/6
                    heightButton: parent.height*0.45
                    fontPointSize: Screen.width*0.00625 //12
                    bgColorButton : MyStyle.colorPrimary
                    onBtnClicked:  {
                        progressBar.visible = false
                        idFileDialog.open()
                    }
                }

                MyTextField{
                    id: destTextfield
                    width: parent.width*0.3
                    height: parent.height*0.5
                    anchors.bottom: parent.bottom
                    font.pointSize: Screen.width*0.005
                    enabled: false
                }
        }
        Column{
            width: parent.width-parent.padding*2
            spacing: height/10
            Text {
                anchors.right: parent.right
                text: "فوترهای مورد نظر خود را انتخاب نمایید:"
                color: MyStyle.colorText
            }

            Row{
                layoutDirection: Qt.RightToLeft
                width: parent.width
                spacing: parent.width/10
                Row{
                    layoutDirection: Qt.RightToLeft
                    CheckBox {
                        checked: ImageProcessingProvider.getIsLabelInFooter()
                        onCheckStateChanged: ImageProcessingProvider.setIsLabelInFooter(checked)
                    }
                    Text {
                        width: parent.width/6
                        text: "برچسب"
                        font.pointSize: Screen.width*0.0057 //11
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Row{
                    layoutDirection: Qt.RightToLeft
                    CheckBox {
                        checked: ImageProcessingProvider.getIsVoltageInFooter()
                        onCheckStateChanged: ImageProcessingProvider.setIsVoltageInFooter(checked)
                    }

                    Text {
                        width: parent.width/6
                        text: "ولتاژ"
                        font.pointSize: Screen.width*0.0057 //11
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    CheckBox {
                        checked: ImageProcessingProvider.getIsCurrentInFooter()
                        onCheckStateChanged: ImageProcessingProvider.setIsCurrentInFooter(checked)
                    }
                    Text {
                        width: parent.width/6
                        text: "جریان"
                        font.pointSize: Screen.width*0.0057 //11
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    CheckBox {
                        checked: ImageProcessingProvider.getIsGainInFooter()
                        onCheckStateChanged: ImageProcessingProvider.setIsGainInFooter(checked)
                    }
                    Text {
                        width: parent.width/6
                        text: "گین"
                        font.pointSize: Screen.width*0.0057 //11
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    CheckBox {
                        checked: ImageProcessingProvider.getIsExpuserInFooter()
                        onCheckStateChanged: ImageProcessingProvider.setIsExpuserInFooter(checked)
                    }
                    Text {
                        width: parent.width/6
                        text: "زمان عکسبرداری"
                        font.pointSize: Screen.width*0.0057 //11
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            Row{
                layoutDirection: Qt.RightToLeft
                spacing: Screen.width*0.00415 //8
                padding: Screen.width*0.00833 //16
                width: parent.width
                height: Screen.height*0.02

                Text {
                    font.styleName: "Medium"
                    font.pointSize: Screen.width*0.00625
                    width: parent.width/6
                    text: "تغییر نام به: "
                    anchors.verticalCenter: parent.verticalCenter
                    color: MyStyle.colorText
                }
                MyTextField{
                    id : newname
                    width:parent.width/6//3*parent.width/4 - Screen.height*0.0444 //48
                    height : Screen.height*0.03
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Row{
                layoutDirection: Qt.RightToLeft
                spacing: Screen.width*0.00415 //8
                padding: Screen.width*0.00833 //16
                width: parent.width
                height: Screen.height*0.02               
                visible: newname.text!=""
                Text {
                    font.styleName: "Medium"
                    font.pointSize: Screen.width*0.00625
                    width: parent.width/6
                    text: "شروع سریال از :"
                    anchors.verticalCenter: parent.verticalCenter
                    color: MyStyle.colorText
                }

                MyTextField{
                    id : serialNoStart
                    width:parent.width/6
                    height : Screen.height*0.03
                    text:"1"
                    anchors.verticalCenter: parent.verticalCenter
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                }
            }

            Item{
             width:1
             height: parent.spacing*2
            }
            MyButton{
                id:copyBtn
                textButton: "انتقال"
                widthButton: selectaddress.widthButton
                heightButton: selectaddress.heightButton
                fontPointSize: selectaddress.fontPointSize
//                disableButton: destTextfield.text==""
                anchors.horizontalCenter: parent.horizontalCenter
                onBtnClicked:  {
                    if(destTextfield.text==""){
                        ArmanClass.notify("Error", "لطفا مسیر مقصد را مشخص نمایید!")
                        return
                    }
                    let pname=DatabaseHandler.projectNameGetById(projectId)
                    if(pname===-1){
                        ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۱۷)")
                        popup.close()
                        return
                    }
                    progressBar.visible = true
                    popup.status = 1
                    var datetime=DatabaseHandler.getDateTimeJalali()
                    var datetime_str=datetime.split("/")[0]+"-"+datetime.split("/")[1]+"-"+datetime.split("/")[2].split(" ")[0]
                    console.log(rootProject + projectId + "/org/")
                    console.log(destTextfield.text+"/"+datetime_str+"/"+pname)
                    FileManager.copyN(rootProject + projectId + "/org/", imagesSelectedFilename, destTextfield.text
                                      +"/"+datetime_str+"/"+pname,newname.text,parseInt(serialNoStart.text))
                }
            }
        }

        ProgressBar {
            id : progressBar
            visible: false
            padding: Screen.width*0.00104 //2
            height: Screen.height*0.0111 //12
            width: parent.width-parent.padding*2
            from: FileManager.minimum
            to: FileManager.maximum
            value: FileManager.progress

            background: Rectangle {
                color: MyStyle.colorBackground
                radius: height/2
            }

            contentItem: Item {
                Rectangle {
                    width: progressBar.visualPosition * parent.width
                    height: parent.height
                    color: MyStyle.colorPrimary
                    radius : height/2
                }
            }
        }
    }
}
