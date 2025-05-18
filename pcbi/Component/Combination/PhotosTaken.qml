import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.12
import QtQuick.Controls.Material 2.3
import QtQuick.Layouts 1.3
import Qt.labs.folderlistmodel 2.15
import QtGraphicalEffects 1.15
import "qrc:/"
import "qrc:/Component/Base"

Rectangle {
    id: item
    color: MyStyle.colorBackground
    anchors.leftMargin: 0
    anchors.topMargin: Screen.height*0.0074 //8
    radius: Screen.width*0.00208 //4
    clip: true

    property int myindex:0
    property string addImg
    property int projectId
    property var listDetailImage : getProjectImageByProjectID()
    property string projectName: (ArmanClass.getPname() === "") ? "P103" : ArmanClass.getPname()

    function getProjectImageByProjectID(){
        let projectImages=DatabaseHandler.getProjectImageByProjectID(projectId)
        if(projectImages[0]===-1) ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۳)")
        else return projectImages
    }

    function updateListDetailImage() {
        let projectImages = getProjectImageByProjectID()
        while(listDetailImage.length)
                listDetailImage.pop()

        for(let i = 0; i < projectImages.length; i++) {
            let data = JSON.parse(projectImages[i]);
            listDetailImage.push(data)
        }
    }

    function setListImages(nameimages){

        // fetch all images filtered by project id from db
        var projectImages = getProjectImageByProjectID()

        // clean list
        while(listDetailImage.length)
            listDetailImage.pop()

        // iterate over array and add to the list
        for(var i = 0; i < projectImages.length; i++) {
            var data = JSON.parse(projectImages[i]);
            listDetailImage.push(data)
        }

        // define default directories to use as prefix path
        var rootProject = FileHandler.getRootProject()
        var thumbFormat = FileHandler.getThumbnailFormat()

        var image = new Array
        for( i = 0 ; i < nameimages.length ; i++){
            image[i] = "file://" + rootProject + projectId + "/thumb/" + nameimages[i].filename + thumbFormat
        }
        //console.log("*** " + image)
        return image
    }

    function appendToList(projectImageId) {
        // fetch record from db
        let object = DatabaseHandler.getProjectImageById(projectImageId)
        if(object===-1)  {
            ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۰)")
            return
        }
        // convert to json object and append to list
        var data = JSON.parse(object);
        listDetailImage.push(data)
        myimages.model = setListImages(listDetailImage)
        myimages.positionViewAtEnd()
    }

    function updateImage(index) {
        let preList = myimages.model
        preList[index] = preList[index] + "?" + (new Date()).getTime()
        console.log("myimages.model[index]", myimages.model[index])
        console.log("preList[index]", preList[index])
        myimages.modelUpdated(preList, false)
    }

    Connections {
        target: RealtimeImageProvider
        onSignalNewNormalCapture: function(projectImageId) {
            appendToList(projectImageId)
        }
    }

    PopupSelectImage{
        id:popupSelectImage
        x: ((Screen.width - popupSelectImage.width)/2)
        y: -(Screen.height - item.height -(Screen.height - popupSelectImage.height)/2 )
//        function openme(index, projectId, filename) {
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
             let projectImageObject = listDetailImage[myimages.currentIndex ]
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
             popupSelectImage.initall()
         }

         onPreviousimage: {
            if(myimages.currentIndex<myimages.count-1) {
                myimages.currentIndex += 1
                refresh()
            }
            else ArmanClass.notify("Warning", "انتهای تصاویر")
        }

        onNextimage: {
            if(myimages.currentIndex>0) {
                myimages.currentIndex -= 1
                refresh()

            }
            else ArmanClass.notify("Warning", "انتهای تصاویر")
        }
    }

    Connections {
        target: popupSelectImage
        onUpdateListImageGallery:updateListDetailImage()
    }

    AlertPopupWithAction{
        id: popupDeleteImage
        y : (projectName === "OD") ? -Screen.height/2 : -(Screen.height - item.height)/2
        x : (projectName === "OD") ? -Screen.width/2 + Screen.width/8 : (parent.width + 0.46*Screen.height - Screen.height*0.06481 /*70*/)/2
        width: Screen.width/6
        height: Screen.height/6
        modal: true
        focus: true
        textAlert: "آیا از حذف عکس موردنظر مطمئن هستید؟"
        onOkBtnClicked:{
            let index = myimages.currentIndex
            let projectImage= listDetailImage[index]
            let projectImagesCount = listDetailImage.length
            let errorcode=DatabaseHandler.deleteProjectImage(projectImage.id)
            if(errorcode)  ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۰۹)")
            else               ArmanClass.notify("Success","حذف عکس با موفقیت انجام شد!")
            FileHandler.deleteProjectImage(projectImage.project_id, projectImage.filename)

            updateListDetailImage()
            myimages.model = setListImages(listDetailImage)
            if(index === projectImagesCount - 1) myimages.positionViewAtIndex(index-1 ,myimages.Beginning)
            else                                 myimages.positionViewAtIndex(index ,myimages.Beginning)
            close()
        }
    }

    ListView {
        id:myimages

        snapMode: ListView.SnapToItem
        clip: true
        maximumFlickVelocity: 10000
        cacheBuffer:1000

        anchors{
            left: parent.leftmyimages
            leftMargin: Screen.width*0.00833 //16
            verticalCenter: parent.verticalCenter
        }

        orientation: ListView.Horizontal
        spacing: Screen.width*0.00625 //12
        width: parent.width-Screen.width*0.01666 //32
        height: parent.height-Screen.height*0.01481 //16

        ScrollBar.horizontal: ScrollBar {
            id: horizontalScrollBar
            active: pressed || myimages.moving || listLeft.pressed || listRight.pressed
            orientation: Qt.Horizontal
            opacity: active ? 1:0
            Behavior on opacity {NumberAnimation {duration: 500}}

            contentItem: Rectangle {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: -Screen.height*0.0037 //4
                implicitWidth: Screen.width*0.00833 //16
                radius:1 + Screen.width*0.00052 //1
                implicitHeight: Screen.height*0.00185 //2
                color: MyStyle.colorPrimary
            }
        }

        Component.onCompleted: {
            updateListDetailImage()
            myimages.model = setListImages(listDetailImage)
            myimages.positionViewAtEnd()
        }

        Component {
            id: fileDelegate
            Row{
                Rectangle{
                    visible: (index === 0) ? true : false
                    width: parent.height/4
                    height: parent.height/4
                    color: "transparent"
                }
                Image {
                    id: imageListview
                    width: myimages.height -Screen.height*0.0074 //8
                    height: myimages.height -Screen.height*0.0074 //8

                    smooth: true
                    source: modelData
                    property bool rounded: true
                    property bool adapt: true

                    layer.enabled: rounded
                    layer.effect: OpacityMask {
                        maskSource: Item {
                            width: imageListview.width
                            height: imageListview.height
                            Rectangle {
                                anchors.centerIn: parent
                                width: imageListview.adapt ? imageListview.width : Math.min(imageListview.width, imageListview.height)
                                height: imageListview.adapt ? imageListview.height : width
                                radius: Screen.width*0.004166 //8
                            }
                        }
                    }

                    Column{
                        id: photosTakens
                        opacity: 0
                        width: parent.width
                        height: parent.height
                        spacing: 0
                        states: [
                            State {
                                name: "unvisible"
                                PropertyChanges {
                                    target: photosTakens
                                    opacity : 0
                                }
                            },
                            State {
                                name: "visible"
                                PropertyChanges {
                                    target: photosTakens
                                    opacity : 1
                                }
                            }
                        ]
                        transitions:
                            Transition {
                            NumberAnimation { property: "opacity"; duration: 200}
                        }

                        Rectangle{
                            id:hoverDarkRectangle
                            width: parent.width
                            height: parent.height-Screen.height*0.02592 //28
                            color: "black"
                            opacity: 0.8
                            Text {
                                anchors.fill:parent
                                anchors.margins: Screen.width*0.00208 //4
                                wrapMode : Text.WordWrap
                                text: "ID:   "+listDetailImage[index].id+"\nLABEL:   "+listDetailImage[index].label+"\nVOL:   "+listDetailImage[index].voltage+"\nCUR:   "+listDetailImage[index].current+"\n EXP:   "+listDetailImage[index].exposure/1000+"\n GAIN:   "+listDetailImage[index].gamma
                                color: "white"
                                font.pointSize: Screen.width*0.0035
                                lineHeight : 1
                            }
                        }
                        Rectangle{
                            id:buttonDeleteImage
                            width: parent.width
                            height: Screen.height*0.02592 //28
                            color: MyStyle.colorErorr
//                            anchors.bottom: parent.bottom
                            Text {
                                text: "حذف"
                                anchors.centerIn: parent
                                font.styleName: "Medium"
                                font.pointSize: Screen.width*0.00625 //12
                                color: "white"
                            }
                            MouseArea{
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: photosTakens.state = "visible"
                                onExited: photosTakens.state = "unvisible"
                                onClicked: {
                                    myimages.currentIndex = index
                                    popupDeleteImage.open()
                                }
                            }
                        }
                    }
                    MouseArea{
                        anchors.left: parent.left
                        anchors.top: parent.top
                        width: parent.width
                        height: parent.height-Screen.height*0.02962 //32
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: {
                            photosTakens.state = "visible"
                        }
                        onExited: {
                            photosTakens.state = "unvisible"
                        }
                        onClicked: {
                            myimages.currentIndex = index
                            let projectImageObject = listDetailImage[index]
                            let isExists = FileHandler.isOriginalImageExists(projectImageObject.project_id, projectImageObject.filename)
                            if (!isExists)
                            {
                                ArmanClass.notify("Warning", "فایل تصویر مورد نظر پیدا نشد لطفا مجدد امتحان نمایید")
                                return
                            }

                            // extract details of project image into two variables
                            let projectId = projectImageObject.project_id
                            let filename = projectImageObject.filename
                            let imageId = projectImageObject.id
                            let label = projectImageObject.label
                            let nofparts = projectImageObject.nofparts
                            let nofrows = projectImageObject.nofrows
                            let nofcols = projectImageObject.nofcols
                            let isvisibleimage=(projectImageObject.voltage===0 && projectImageObject.current===0 && projectImageObject.exposure===0)?1:0
                            let labelList = DatabaseHandler.getLabelList(imageId)
                            if(labelList[0]===-1)
                                    ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۵)")
                            // load the image with image processing provider
                            ImageProcessingProvider.loadImage(projectId, filename)

                            // open the popup
//                            popupSelectImage.openme(index, projectId, filename)
                            popupSelectImage.openme(index, projectId, imageId,filename,label,nofparts,nofrows,nofcols,labelList,isvisibleimage)
                        }
                    }
                    Connections {
                        target: popupSelectImage
                        function onUpdateProjectImage(index, projectId, filename) {
                            imageListview.source=""
                            imageListview.source= modelData
                        }
                    }
                }
                Rectangle{
                    visible: (index === myimages.count-1) ? true : false
                    width: parent.height
                    height: parent.height
                    color: "transparent"
                }
            }
        }
        delegate: fileDelegate
    }
    Rectangle{
        anchors{
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        id:rightListview
        width: parent.height; height: parent.height-Screen.height*0.02222 //24

        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#00000000" }
            GradientStop { position: 0.8; color: MyStyle.colorBackground }

        }

        MyIcon {
            id: iconRightList
            sourceIcon: "qrc:/icons/right.svg"
            colorIcon: MyStyle.colorText
            anchors{
                right: parent.right
                rightMargin: Screen.width*0.004166 //8
                verticalCenter: parent.verticalCenter
            }
            MouseArea{
                anchors.fill: parent
                id: listRight
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                onEntered: iconRightList.colorIcon = MyStyle.colorPrimary
                onExited: iconRightList.colorIcon = MyStyle.colorText
                SmoothedAnimation {
                    target: myimages
                    property: "contentX"
                    running: listRight.pressed
                    to: myimages.contentWidth - myimages.width
                    velocity: 1000
                }
                onReleased: {
                    if (!myimages.atXEnd)
                        myimages.flick(0, -1000)
                }
            }
        }

    }

    Rectangle{
        anchors.verticalCenter: parent.verticalCenter
        id:leftListview
        width: parent.height; height: parent.height-Screen.height*0.02222 //24

        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 1.0; color: "#00000000" }
            GradientStop { position: 0.1; color: MyStyle.colorBackground }

        }
        MyIcon {
            id: iconLeftList
            sourceIcon: "qrc:/icons/left.svg"
            colorIcon: MyStyle.colorText
            anchors{
                left: parent.left
                leftMargin: Screen.width*0.004166 //8
                verticalCenter: parent.verticalCenter
            }
            MouseArea{
                anchors.fill: parent
                id: listLeft
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                onEntered: iconLeftList.colorIcon = MyStyle.colorPrimary
                onExited: iconLeftList.colorIcon = MyStyle.colorText
                SmoothedAnimation {
                    target: myimages
                    property: "contentX"
                    running: listLeft.pressed
                    velocity: 1000
                    to: 0
                }
                onReleased: {
                    if (!myimages.atXBeginning)
                        myimages.flick(0, 1000)
                }
            }
        }
    }

}
