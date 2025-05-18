import QtQuick 2.9
import QtQuick.Controls 2.12
import QtQuick.Window 2.15
import "qrc:/"
import "../Base"

Popup {
    id: item
    width: (idTextRow.width > columnsx*100+2*padding) ? idTextRow.width+2*padding : columnsx*100+2*padding
    height: idColumn.height+2*padding
    modal: true
    focus: true
    closePolicy : Popup.NoAutoClose
    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }

    property int rowsx: 3
    property int columnsx: 3
    property var listImage: []
    property var listImageName: []
    property int counter: 0
    property int index: 0
    property bool end: false
    property var rootProject : FileHandler.getRootProject()
    property var thumbFormat : FileHandler.getThumbnailFormat()
    property var orgFormat : FileHandler.getOriginalFormat()
    property int projectId

    function flowStich(counter){
        if (Math.floor(counter/columnsx) % 2 == 0 )
            index = Math.floor(counter/columnsx)*columnsx + (columnsx - 1) - ((counter%columnsx))
        else if (Math.floor(counter/columnsx) % 2 == 1){
            index = Math.floor(counter/columnsx)*columnsx + ((counter%columnsx))
        }
    }

    function nextStep(filename) {
        let fds = listImage
        flowStich(counter)
        fds[index] =  "file://" + rootProject + projectId + "/thumb/"+ filename + thumbFormat
        listImageName[index] = filename
        listImage = fds
        counter++
    }

    function show(rowss, columnss, projectindex){
        rowsx= rowss
        columnsx= columnss
        projectId = projectindex
        end = false
        listImageName = []
        listImage = []
        index = 0
        counter = 0
        item.open()

    }
    function endAutoCapture(projectId, exposure, gain, voltage, current,userId){
        let filename = ImageProcessingProvider.stitcher(listImageName,  projectId , columnsx , rowsx , 1 , 5) ;
        DatabaseHandler.insertProjectImage(filename, projectId, exposure, gain, voltage, current, -1, -1, 0,"",1,1,1,userId)
        idStitchResult.source = "file://" + FileHandler.getRootProject() + projectId + "/org/" + filename +FileHandler.getOriginalFormat()
        let newProjectImage = DatabaseHandler.getProjectImageByFilename(filename)
        if(newProjectImage===-1){
            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۱)")
            end = true;
            return;
        }
        let jsonObject = JSON.parse(newProjectImage)
        RealtimeImageProvider.addNewImage(jsonObject.id)
        end = true;
    }

    Rectangle{
        id: bgPopup
        anchors.fill: parent
        width: parent.width
        height: parent.width
        color: "transparent"

        Column{
            id: idColumn
            width: parent.width
            spacing: Screen.height*0.0111 //12
            Column{
                id: idprev
                visible: !end
                width: parent.width
                spacing: Screen.height*0.0111 //12
                Grid{
                    columns: columnsx
                    rows: rowsx
                    spacing: 1 + Screen.width*0.00052 //1
                    anchors.horizontalCenter: parent.horizontalCenter
                    Repeater{
                        model: rowsx*columnsx
                        Rectangle{
                            width: rowsx>=7 ? Screen.width*0.03645 /*70*/ : Screen.width*0.05208 /*100*/;
                            height: rowsx>=7 ? Screen.height*0.06481 /*70*/ : Screen.height*0.09259 /*100*/;
                            color: MyStyle.colorNeutral
                            Image {
                                id: idImage
                                source: listImage[index] ? listImage[index] : ""//"qrc:/Images/project2/1.jpg"
                                anchors.fill: parent
                            }
                        }
                    }
                }
                Rectangle{//Divider
                    width: parent.width-Screen.width*0.0333 //64
                    height: 1 + Screen.height*0.000925 //1
                    color: MyStyle.colorPrimaryLight
                    opacity: 0.2
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                Row{
                    id: idTextRow
                    anchors.horizontalCenter: parent.horizontalCenter
                    layoutDirection: Qt.RightToLeft
                    spacing: Screen.width*0.00208 //4
                    Image {
                        id: loadingImage
                        source:
                            if (MyStyle.colorStyle === "1" || MyStyle.colorStyle === "2") "qrc:/Images/loadingWhite.png"
                            else if (MyStyle.colorStyle === "3" || MyStyle.colorStyle === "4") "qrc:/Images/loadingBlack.png"
                        width: Screen.width*0.0125 //24
                        height: Screen.height*0.02222 //24
                        NumberAnimation on rotation {
                            from: 0; to: 360; running: loadingImage.visible == true;
                            loops: Animation.Infinite; duration: 1500;
                        }
                    }
                    Text{
                        text: (counter >= rowsx*columnsx) ? "سامانه در حال پردازش می باشد ..." : "سامانه در حال عکسبرداری می باشد ..."
                        color: MyStyle.colorText
                        font.pointSize: Screen.width*0.00729 //14
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Rectangle{//Divider
                    width: parent.width-Screen.width*0.0333 //64
                    height: 1 + Screen.height*0.000925 //1
                    color: MyStyle.colorPrimaryLight
                    opacity: 0.2
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                MyButton{
                    widthButton:Screen.width*0.08541 //164
                    heightButton: Screen.height*0.0444 //48
                    textButton : "لغو"
                    fontPointSize : Screen.width*0.00729 //14
                    colorTextButton: MyStyle.colorErorr
                    bgColorButton: "transparent"
                    borderColorButton: MyStyle.colorErorr
                    widthBorderButton: Screen.width*0.00104 //2
                    hoverColorBorderButton : MyStyle.colorErorrLight
                    hoverColorTextButton: MyStyle.colorErorrLight
                    hoverColorBgButton: "transparent"
                    anchors.horizontalCenter: parent.horizontalCenter
                    onBtnClicked :{
                        item.close()
                        GCUHandler.stop()
                        RealtimeImageProvider.stopCamera()
                        CCUHandler.stopAutoCapture()
                        CCUHandler.homing()

                    }
                }
            }
            Column{
                id: idStichImage
                width: bgPopup.width
                visible: end
                spacing: Screen.height*0.0111 //12
                Image {
                    id:idStitchResult
                    width: parent.width
                    height: parent.width
                }
                Row{
                    width: parent.width
                    height: Screen.height*0.0444 //48
                    spacing: Screen.width*0.004166 //8
                    layoutDirection: Qt.RightToLeft
                    MyButton{
                        widthButton: (parent.width-8)/2
                        visible:false
                        heightButton: Screen.height*0.0444 //48
                        textButton : "ذخیره"
                        fontPointSize : Screen.width*0.00729 //14
                        onBtnClicked :{
                        }
                    }
                    MyButton{
                        widthButton: (parent.width-Screen.width*0.004166 /*8*/)/2
                        heightButton: Screen.height*0.0444 //48
                        textButton : "لغو"
                        fontPointSize : Screen.width*0.00729 //14
                        colorTextButton: MyStyle.colorErorr
                        bgColorButton: "transparent"
                        borderColorButton: MyStyle.colorErorr
                        widthBorderButton: Screen.width*0.00104 //2
                        hoverColorBorderButton : MyStyle.colorErorrLight
                        hoverColorTextButton: MyStyle.colorErorrLight
                        hoverColorBgButton: "transparent"
                        onBtnClicked :{
                            item.close()
                        }
                    }
                }
            }
        }
    }
}
