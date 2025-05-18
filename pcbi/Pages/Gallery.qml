import QtQuick 2.9
import QtGraphicalEffects 1.15
import QtQuick.Controls 2.5
import QtQuick.Window 2.3
import "qrc:/"
import "qrc:/Component/Base"
import "qrc:/Component/Combination"

Item {
    id: item
    property int projectId
    property int projectCurrentPage
    property int searchmode:0
    property int numberInRow: 10
    property int currentIndex
    property int numberImageGridView: numberInRow*5
    property int totalPage: Math.ceil(listDetailImage.length / numberImageGridView)
    property int numberSelectedImage: 0
    property bool selectable: false
    property string operaionEnabled: ""
    property var projectName
    property var listImageSelected: []
    property var listDetailImage : getProjectImageByProjectID()
    property var listImage : new Array
    property var rootProject : FileHandler.getRootProject()
    property var thumbFormat : FileHandler.getThumbnailFormat()
    property var orgFormat : FileHandler.getOriginalFormat()
    signal btnBackClicked(int projectCurrentPage)
    property int  maxCurrentIndex: ImageProcessingProvider.getMaxCurrentIndex()
    property string help_file_path:"file:///usr/share/amf/pcbi/p10x/"+ArmanClass.getPname().toLowerCase()+"/gallery.pdf"

    function getProjectImageByProjectID(){
        let projectImages=DatabaseHandler.getProjectImageByProjectID(projectId)
        if(projectImages[0]===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۳)")
        else return projectImages.reverse()
    }

    function galleryupdate(){
        listDetailImage = getProjectImageByProjectID()
        initialList()
        updateListDetailImage(idPagination.currentPage)
    }

    Component.onCompleted: {
        galleryupdate()
        delbutton.disableButton=false
        exportbutton.disableButton=false
//        footerbutton.disableButton=false
    }

    function initialList(){
        listImage.length=0
        listDetailImage.map((image, index) => {
                                var data = JSON.parse(image);
                                listImage[index]= {
                                    "id": data.id,
                                    "voltage": data.voltage,
                                    "current": data.current,
                                    "exposure": data.exposure,
                                    "gain": data.gain,
                                    "gamma": data.gamma,
                                    "orderx": data.orderx,
                                    "ordery": data.ordery,
                                    "filename": data.filename,
                                    "project_id": data.project_id,
                                    "is_edit": data.is_edit,
                                    "label": data.label,
                                    "nofparts": data.nofparts,
                                    "nofrows": data.nofrows,
                                    "nofcols": data.nofcols,
                                    "selected": false}
                            })
    }

    function updateListDetailImage(page) {
        //var projectImages = DatabaseHandler.getProjectImageByProjectID(projectId)
        idDataGallery.clear()
        for(var i = (page-1)*numberImageGridView; i < Math.min(page*numberImageGridView,listImage.length); i++) {

            var data = listImage[i];
            idDataGallery.append({
                                     "id": data.id,
                                     "voltage": data.voltage,
                                     "current": data.current,
                                     "exposure": data.exposure,
                                     "gain": data.gain,
                                     "gamma": data.gamma,
                                     "orderx": data.orderx,
                                     "ordery": data.ordery,
                                     "filename": data.filename,
                                     "project_id": data.project_id,
                                     "is_edit": data.is_edit,
                                     "label": data.label,
                                     "nofparts": data.nofparts,
                                     "nofrows": data.nofrows,
                                     "nofcols": data.nofcols,
                                     "selected": data.selected,
                                 })
        }
    }

    function zoomOutIn( zoom ) {
        // Zoom Out
        if(zoom === true){
            if(numberInRow<16) {
                numberInRow++
                numberImageGridView = numberInRow*Math.floor(idGridViewGallery.height/(idGridViewGallery.width/numberInRow))
                totalPage = Math.ceil(listDetailImage.length / numberImageGridView)
                if(idPagination.currentPage <= totalPage){
                    updateListDetailImage(idPagination.currentPage)
                } else{
                    idPagination.currentPage = totalPage
                    updateListDetailImage(idPagination.currentPage)
                }
                totalPage= Math.ceil(listDetailImage.length / numberImageGridView)
            }
        }
        // Zoom In
        if(zoom === false){
            if(numberInRow>2)
                numberInRow--
            numberImageGridView = numberInRow*Math.floor(idGridViewGallery.height/(idGridViewGallery.width/numberInRow))
            totalPage = Math.ceil(listDetailImage.length / numberImageGridView)
            if(idPagination.currentPage <= totalPage){
                updateListDetailImage(idPagination.currentPage)
            } else{
                idPagination.currentPage = totalPage
                updateListDetailImage(idPagination.currentPage)
            }
            totalPage= Math.ceil(listDetailImage.length / numberImageGridView)
        }
    }

    AlertPopupWithAction{
        id: popupDeleteImage
        anchors.centerIn: parent
        width: Screen.width/6
        height: Screen.height/6
        modal: true
        focus: true
        textAlert: "آیا از حذف عکسهای موردنظر مطمئن هستید؟"
        onOkBtnClicked:{
            for(var i=0; i<listImageSelected.length; i++){
                let errorcode=DatabaseHandler.deleteProjectImage(listImageSelected[i].id)
                if(errorcode)  ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۰۹)")
                else               ArmanClass.notify("Success","حذف عکس با موفقیت انجام شد!")
                FileHandler.deleteProjectImage(projectId, listImageSelected[i].filename)
                //delete single image without select
            }
            galleryupdate()
            numberSelectedImage = 0
            close()
        }
    }

    PopupSelectImage{
        id: popupSelectImage
        anchors.centerIn: parent
        function openme(index, projectId, imageId,filename , label,nofparts,nofrows,nofcols,labelList,isvisibleimage) {
            // store the index of project image in list item(using in update project image)
            popupSelectImage.index = index

            // set the details of project image to popup
            popupSelectImage.projectId = projectId
            popupSelectImage.filename = filename
            popupSelectImage.label = label
            popupSelectImage.imageId = imageId
            popupSelectImage.nofparts = nofparts
            popupSelectImage.nofrows = nofrows
            popupSelectImage.nofcols = nofcols
            popupSelectImage.labelList = labelList
            popupSelectImage.isvisibleimage = isvisibleimage
            // invoke built-in function to open the popup
            open()

            // invoke this to reset previous components changes like median, contrast, ...
            reset();
        }
        function refresh(){
            let projectImageObject = listImage[currentIndex ]
            popupSelectImage.filename = projectImageObject.filename
            popupSelectImage.label = projectImageObject.label
            popupSelectImage.imageId = projectImageObject.id
            popupSelectImage.nofparts = projectImageObject.nofparts
            popupSelectImage.nofrows = projectImageObject.nofrows
            popupSelectImage.nofcols = projectImageObject.nofcols
            popupSelectImage.isvisibleimage=(projectImageObject.voltage===0 && projectImageObject.current===0 && projectImageObject.exposure===0)?1:0
            popupSelectImage.labelList = DatabaseHandler.getLabelList(projectImageObject.id)
            if(popupSelectImage.labelList[0]===-1)
                ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۵)")
            ImageProcessingProvider.loadImage(projectImageObject.project_id, projectImageObject.filename)
            ImageProcessingProvider.seCurrentIndex(currentIndex)
            popupSelectImage.initall()
        }
        onNextimage: {
            if(currentIndex<(numberImageGridView*(totalPage-1)) + idDataGallery.count-1 ) {
                currentIndex += 1
                refresh()
            }
            else ArmanClass.notify("Warning", "انتهای تصاویر")
        }

        onPreviousimage: {
            if(currentIndex>0) {
                currentIndex -= 1
                refresh()
            }
            else ArmanClass.notify("Warning", "انتهای تصاویر")
        }

        onUpdateListImageGallery :galleryupdate()
    }

    ExportPopup{
        id: popupExport
        projectId: item.projectId
        modal:true
    }

    PopupFooter{
        id: popupFooter
    }

    Column{
        width: parent.width-Screen.width*0.0125 //24
        height: parent.height
        spacing: Screen.height*0.0074 //8
        anchors.horizontalCenter: parent.horizontalCenter
        topPadding: Screen.height*0.0074 //8
        //------------------------------ Operation Gallery ------------------------------//
        Rectangle{
            width: parent.width
            height: Screen.height*0.037 //40
            color: "transparent"
            Rectangle{
                height: parent.height
                width: parent.width/2
                color: "transparent"
                anchors.right: parent.right
                Row{
                    anchors.fill: parent
                    layoutDirection: Qt.RightToLeft
                    spacing: Screen.width*0.00625 //12
                    MyButton{
                        widthButton: Screen.width*0.01875 //36
                        heightButton: Screen.height*0.0333 //36
                        anchors.verticalCenter: parent.verticalCenter
                        sourceIcon: "qrc:/icons/back.svg"
                        onBtnClicked: {
                            btnBackClicked(projectCurrentPage)
                            for(let i=0 ; i <idDataGallery.count; i++){
                                idDataGallery.setProperty(i, "selected", false)
                                listImageSelected.pop()
                            }
                        }
                    }
                    Text{
                        text: "گالری " + projectName
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                        font.styleName: "Medium"
                    }
                }
            }
            Rectangle{
                height: parent.height
                width: parent.width/2
                color: "transparent"
                anchors.left: parent.left

                Row{
                    anchors.fill: parent
                    spacing: Screen.width*0.00625 //12
                    MyIcon{
                        visible:searchmode!=1
                        sourceIcon: "qrc:/icons/help-circle.svg"
                        colorIcon: MyStyle.colorPrimary
                        sizeIcon: Screen.width*0.01875//36
                        anchors.verticalCenter: parent.verticalCenter
                        //                        anchors.left: parent.left
                        MouseArea{
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Qt.openUrlExternally(help_file_path)
                        }
                    }
                    Rectangle{
                        width: idRowZoom.width
                        height: Screen.height*0.03518 //38
                        color: "transparent"
                        border.width: Screen.width*0.00104 //2
                        border.color: MyStyle.colorPrimary
                        anchors.verticalCenter: parent.verticalCenter
                        radius: Screen.width*0.00625 //12
                        Row{
                            id: idRowZoom
                            height: parent.height
                            MyButton{
                                widthButton : Screen.width*0.025 //48
                                heightButton : parent.height
                                fontPointSize : Screen.width*0.00625 //12
                                sourceIcon: "qrc:/icons/zoom-out.svg"
                                bgColorButton: "transparent"
                                borderColorButton: "transparent"
                                hoverColorBorderButton: "transparent"
                                hoverColorBgButton: "transparent"
                                onBtnClicked: {
                                    zoomOutIn(true)
                                }
                            }
                            Rectangle{///Divider
                                width: 1 + Screen.width*0.00104 //2
                                height: parent.height-Screen.height*0.0111 //12
                                anchors.verticalCenter: parent.verticalCenter
                                color: MyStyle.colorPrimary
                            }
                            MyButton{
                                widthButton : Screen.width*0.025 //48
                                heightButton : parent.height
                                fontPointSize : Screen.width*0.00625 //12
                                sourceIcon: "qrc:/icons/zoom-in.svg"
                                bgColorButton: "transparent"
                                borderColorButton: "transparent"
                                hoverColorBorderButton: "transparent"
                                hoverColorBgButton: "transparent"
                                onBtnClicked: {
                                    zoomOutIn(false)
                                }
                            }
                        }
                    }
                    MyButton{
                        id:delbutton
                        widthButton: Screen.width*0.06458 //124
                        heightButton : Screen.height*0.037 //40
                        sizeIcon: Screen.width*0.01041 //20
                        fontPointSize : Screen.width*0.00625 //12
                        textButton : "حذف"
                        bgColorButton: MyStyle.colorErorr
                        hoverColorBgButton: MyStyle.colorErorrLight
                        sourceIcon: "qrc:/icons/trash.svg"
                        anchors.verticalCenter: parent.verticalCenter
                        onBtnClicked: {
                            selectable = true
                            exportbutton.disableButton=true
//                            footerbutton.disableButton=true
                            idTextHelpOperationSelecteImage.text= "برای حذف عکس های موردنظر خود را انتخاب کنید."
                            operaionEnabled= "Delete"
                        }
                    }
                    MyButton{
                        id:exportbutton
                        widthButton: Screen.width*0.08541 //164
                        heightButton : Screen.height*0.037 //40
                        sourceIcon: "qrc:/icons/download.svg"
                        sizeIcon: Screen.width*0.01041 //20
                        fontPointSize : Screen.width*0.00625 //12
                        textButton : "دریافت خروجی"
                        anchors.verticalCenter: parent.verticalCenter
                        onBtnClicked: {
                            selectable = true
                            delbutton.disableButton=true
//                            footerbutton.disableButton=true
                            idTextHelpOperationSelecteImage.text= "برای دریافت خروجی عکس های موردنظر خود را انتخاب کنید."
                            operaionEnabled= "Export"
                        }
                    }
//                    MyButton{
//                        id:footerbutton
//                        widthButton: 164
//                        heightButton : 40
//                        //                        sourceIcon: "qrc:/icons/download.svg"
//                        sizeIcon: 20
//                        fontPointSize : 12
//                        textButton : "تنظیم فوتر"
//                        anchors.verticalCenter: parent.verticalCenter
//                        onBtnClicked: {
//                            popupFooter.open()
//                        }
//                    }
                }
            }
        }
        Rectangle{///Divider
            width: parent.width
            height: 1 + Screen.height*0.000925 //1
            color: MyStyle.colorPrimary
        }
        //------------------------------ Operation Selected Image ------------------------------//
        Rectangle{
            visible: (selectable) ? true : false
            width: parent.width
            height: Screen.height*0.037 //40
            color: "transparent"
            Row{
                anchors.fill: parent
                layoutDirection: Qt.RightToLeft
                Rectangle{
                    height: parent.height
                    width: parent.width/2
                    color: "transparent"
                    Row{
                        anchors.fill: parent
                        layoutDirection: Qt.RightToLeft
                        spacing: Screen.width*0.004166 //8
                        MyIcon{
                            sourceIcon: "qrc:/icons/info.svg"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            id: idTextHelpOperationSelecteImage
                            text: "برای حذف عکس های موردنظر خود را انتخاب کنید."
                            anchors.verticalCenter: parent.verticalCenter
                            color: MyStyle.colorText
                        }
                    }
                }
                Rectangle{
                    height: parent.height
                    width: parent.width/2
                    color: "transparent"
                    Row{
                        anchors.fill: parent
                        spacing: Screen.width*0.00833 //16
                        Row{
                            height: parent.height
                            leftPadding: Screen.width*0.004166 //8
                            spacing: Screen.width*0.004166 //8
                            MyButton{
                                widthButton: Screen.width*0.06458 //124
                                heightButton : Screen.height*0.037 //40
                                sizeIcon: Screen.width*0.01041 //20
                                fontPointSize : Screen.width*0.00625 //12
                                textButton : "انصراف"
                                anchors.verticalCenter: parent.verticalCenter
                                colorTextButton: MyStyle.colorErorr
                                borderColorButton: MyStyle.colorErorr
                                widthBorderButton: Screen.width*0.00104 //2
                                bgColorButton: "transparent"
                                hoverColorBgButton: "transparent"
                                hoverColorTextButton: MyStyle.colorErorrLight
                                hoverColorBorderButton: MyStyle.colorErorrLight
                                onBtnClicked: {
                                    selectable = false
                                    delbutton.disableButton=false
                                    exportbutton.disableButton=false
//                                    footerbutton.disableButton=false
                                    for(let i=0 ; i <idDataGallery.count; i++){
                                        idDataGallery.setProperty(i, "selected", false)
                                    }

                                    numberSelectedImage = 0
                                    listDetailImage.map((image, index) => {
                                                            var data = JSON.parse(image);
                                                            listImage[index].selected = false
                                                        })
                                }
                            }
                            MyButton{
                                widthButton: Screen.width*0.05208 //100
                                heightButton : Screen.height*0.037 //40
                                sourceIcon: "qrc:/icons/check.svg"
                                sizeIcon: Screen.width*0.01041 //20
                                fontPointSize : Screen.width*0.00625 //12
                                widthBorderButton: Screen.width*0.00104 //2
                                textButton : "تایید"
                                anchors.verticalCenter: parent.verticalCenter
                                onBtnClicked: {
                                    listImageSelected= []
                                    for(let i=0 ; i<listImage.length; i++){
                                        if(listImage[i].selected === true){
                                            let imageId = parseInt(listImage[i].id)
                                            let filename = listImage[i].filename
                                            listImageSelected.push({"id":imageId, "filename":filename})
                                        }
                                    }
                                    if(listImageSelected.length===0){
                                        ArmanClass.notify("Error","هیچ عکسی انتخاب نشده است!")
                                        return
                                    }
                                    //------------------------------ Delete Images from ListModel ------------------------------//
                                    if(operaionEnabled === "Delete"){
                                        popupDeleteImage.open()
                                    }
                                    if(operaionEnabled === "Export"){
                                        popupExport.imagesSelected= listImageSelected
                                        popupExport.loadImages()
                                        popupExport.open()
                                    }
                                }
                            }
                        }
                        Rectangle{ //divider
                            width: 1 + Screen.width*0.00052 //1
                            height: parent.height-Screen.height*0.0074 //8
                            color: MyStyle.colorPrimary
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Row{
                            height: parent.height
                            spacing: Screen.width*0.004166 //8
                            MyButton{
                                widthButton: Screen.width*0.07708 //148
                                heightButton : Screen.height*0.037 //40
                                sourceIcon: "qrc:/icons/rectangle.svg"
                                sizeIcon: Screen.width*0.01041 //20
                                fontPointSize : Screen.width*0.00625 //12
                                widthBorderButton: Screen.width*0.00104 //2
                                textButton : "پاک کردن همه"
                                bgColorButton: "transparent"
                                hoverColorBgButton: "transparent"
                                colorTextButton : MyStyle.colorPrimary
                                hoverColorTextButton: MyStyle.colorPrimaryLight
                                borderColorButton: MyStyle.colorPrimary
                                hoverColorBorderButton: MyStyle.colorPrimaryLight
                                anchors.verticalCenter: parent.verticalCenter
                                onBtnClicked: {
                                    selectable = true
                                    for(let i=0 ; i <idDataGallery.count; i++){
                                        idDataGallery.setProperty(i, "selected", false)
                                    }
                                    numberSelectedImage = 0
                                    listDetailImage.map((image, index) => {
                                                            var data = JSON.parse(image);
                                                            listImage[index].selected = false
                                                        })
                                }
                            }
                            MyButton{
                                widthButton: Screen.width*0.07708 //148
                                heightButton : Screen.height*0.037 //40
                                sourceIcon: "qrc:/icons/check-circle1.svg"
                                sizeIcon: Screen.width*0.01041 //20
                                fontPointSize : Screen.width*0.00625 //12
                                widthBorderButton: Screen.width*0.00104 //2
                                textButton : "انتخاب همه"
                                bgColorButton: "transparent"
                                hoverColorBgButton: "transparent"
                                colorTextButton : MyStyle.colorPrimary
                                hoverColorTextButton: MyStyle.colorPrimaryLight
                                borderColorButton: MyStyle.colorPrimary
                                hoverColorBorderButton: MyStyle.colorPrimaryLight
                                anchors.verticalCenter: parent.verticalCenter
                                onBtnClicked: {
                                    selectable = true
                                    for(let i=0 ; i <idDataGallery.count; i++){
                                        idDataGallery.setProperty(i, "selected", true)
                                    }
                                    numberSelectedImage = listImage.length
                                    listDetailImage.map((image, index) => {
                                                            var data = JSON.parse(image);
                                                            listImage[index].selected = true
                                                        })
                                }
                            }
                        }
                        Rectangle{ //divider
                            visible: true//(operaionEnabled === "Export") ? true : false
                            width: 1 + Screen.width*0.00052 //1
                            height: parent.height-Screen.height*0.0074 //8
                            color: MyStyle.colorPrimary
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Row{
                            visible: true//(operaionEnabled === "Export") ? true : false
                            height: parent.height
                            Text {
                                text: "عکس های انتخاب شده : " + numberSelectedImage
                                anchors.verticalCenter: parent.verticalCenter
                                color: MyStyle.colorText
                            }
                        }
                    }
                }
            }
        }
        //------------------------------ Images ------------------------------//
        Rectangle{
            width: parent.width
            height: (selectable) ? parent.height- Screen.height*0.15833 /*40-8-8-1-8-8-40-42-8-8*/ : parent.height- Screen.height*0.10648 /*40-8-8-1-8-42-8-8*/
            color: "transparent"
            GridView {
                id: idGridViewGallery
                anchors.fill: parent
                cellHeight : cellWidth
                cellWidth : parent.width/numberInRow
                clip: true
                layoutDirection: Qt.RightToLeft
                model: ListModel {
                    id: idDataGallery
                }
                delegate: Rectangle{
                    id: idDelegateRectangle
                    width: idGridViewGallery.cellWidth
                    height: idGridViewGallery.cellHeight
                    color: "transparent"
                    border.width: Screen.width*0.00104 //2
                    border.color: (idMouseAreaSelectable.containsMouse && selectable) ? MyStyle.colorPrimary : "transparent"
                    radius: Screen.width*0.00729 //14
                    Image {
                        id: idImage
                        source: "file://" + rootProject + projectId + "/thumb/" + filename + thumbFormat
                        width: parent.width-Screen.width*0.00625 //12
                        height: parent.height-Screen.height*0.0111 //12
                        anchors.centerIn: parent
                        cache: false
                        CheckBox{
                            visible: (selectable) ? true : false
                            text: ""
                            checked: selected
                            anchors{
                                right: parent.right
                                rightMargin: Math.round(160/numberInRow)
                                top: parent.top
                                topMargin: Math.round(160/numberInRow)
                            }
                        }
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
                        //----------------------------- Change Color Selected Image ------------------------------//
                        Rectangle{
                            visible: (selected && selectable) ? true : false
                            anchors.fill: parent
                            radius: Screen.width*0.004166 //8
                            color: MyStyle.colorPrimaryOpacity20
                            border.width: Screen.width*0.00208 //4
                            border.color: MyStyle.colorPrimary
                        }
                        //----------------------------- Detail Image ------------------------------//
                        Column{
                            id: idColumnImage
                            opacity: 0
                            anchors.fill: parent
                            spacing: 0
                            states: [
                                State { name: "unvisible";  PropertyChanges { target: idColumnImage; opacity : 0 } },
                                State { name: "visible";  PropertyChanges { target: idColumnImage;  opacity : 1 } }
                            ]
                            transitions:
                                Transition { NumberAnimation { property: "opacity"; duration: 200} }
                            Rectangle{
                                id: idDetailImage
                                height: parent.height-Math.round(320/numberInRow)
                                width: parent.width
                                color: "#AA000000"
                                Text {
                                    text: "ID:   "+idDataGallery.get(index).id+"\nLABEL:   "+idDataGallery.get(index).label+"\nVOL: "+idDataGallery.get(index).voltage+"\nCUR: "+idDataGallery.get(index).current+"\nEXP: "+idDataGallery.get(index).exposure/1000+"\nGAIN: " + idDataGallery.get(index).gamma
                                    padding: Math.round(100/numberInRow)
                                    color: MyStyle.colorText
                                    font.pixelSize: Math.round(100/numberInRow)
                                }
                            }
                            //----------------------------- Delete Button ------------------------------//
                            Rectangle{
                                id:buttonDeleteImage
                                width: parent.width
                                height: Math.round(320/numberInRow)
                                color: MyStyle.colorErorr
                                Text {
                                    text: "حذف"
                                    anchors.centerIn: parent
                                    font.styleName: "Medium"
                                    color: "white"
                                    font.pixelSize: (numberInRow<12) ? Math.round(120/numberInRow) : Math.round(120/12)
                                }
                                MouseArea{
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onEntered: idColumnImage.state = "visible"
                                    onExited: idColumnImage.state = "unvisible"
                                    onClicked: {
                                        listImageSelected= []
                                        let imageId = parseInt(idDataGallery.get(index).id)
                                        let filename = idDataGallery.get(index).filename
                                        listImageSelected.push({"id":imageId, "filename":filename})
                                        idDataGallery.get(index).selected=true;
                                        popupDeleteImage.open()
                                    }
                                }
                            }
                        }
                    }
                    MouseArea{
                        visible: (selectable) ? true : false
                        id: idMouseAreaSelectable
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            selected = !selected
                            const found = (element) => element.id === idDataGallery.get(index).id;
                            const indexxx = listImage.findIndex(found);
                            listImage[indexxx].selected = !listImage[indexxx].selected;
                            (listImage[indexxx].selected === true) ? numberSelectedImage++ : numberSelectedImage--
                        }
                    }
                    MouseArea{
                        visible: (!selectable) ? true : false
                        id: idMouseAreaDetailImage
                        width: parent.width
                        height: parent.height-Screen.height*0.02962 //32
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: {
                            idColumnImage.state = "visible"
                        }
                        onExited: {
                            idColumnImage.state = "unvisible"
                        }


                        onClicked: {
                            ArmanClass.changelaguage("us")
                            currentIndex = (idPagination.currentPage-1)*numberImageGridView+index
                            let projectImageObject = listImage[currentIndex]

                            let isExists = FileHandler.isOriginalImageExists(projectImageObject.project_id, projectImageObject.filename)
                            if (!isExists)
                            {
                                ArmanClass.notify("Warning", "فایل تصویر مورد نظر پیدا نشد لطفا مجدد امتحان نمایید")
                                return
                            }

                            // extract details of project image into two variables
                            let imageId = projectImageObject.id
                            let projectId = projectImageObject.project_id
                            let filename = projectImageObject.filename
                            let label = projectImageObject.label
                            let nofparts = projectImageObject.nofparts
                            let nofrows = projectImageObject.nofrows
                            let nofcols = projectImageObject.nofcols
                            let labelList = DatabaseHandler.getLabelList(imageId)
                            let isvisibleimage=(projectImageObject.voltage===0 && projectImageObject.current===0 && projectImageObject.exposure===0)?1:0
                            if(labelList[0]===-1)
                                ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۵)")
                            // load the image with image processing provider
                            ImageProcessingProvider.loadImage(projectId, filename)
                            // open the popup
                            popupSelectImage.openme(index, projectId, imageId,filename,label,nofparts,nofrows,nofcols,labelList,isvisibleimage)
                        }
                    }
                }
            }
        }
        NumberPagePaginationTabel{
            id: idPagination
            anchors.horizontalCenter: parent.horizontalCenter
            currentPage: 1
            numberPage: totalPage
            onBtnFirstPageClicked: {
                updateListDetailImage(1)
            }
            onBtnBackCurrentPageClicked: {
                updateListDetailImage(currentPage)
            }
            onBtnNextCurrentPageClicked: {
                updateListDetailImage(currentPage)
            }
            onBtnLastPageClicked: {
                updateListDetailImage(totalPage)
            }
        }
    }
}
