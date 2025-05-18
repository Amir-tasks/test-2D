import QtQuick 2.7
import QtQuick.Controls 2.0
import QtQuick.Layouts 1.0
import QtQuick.Shapes 1.12
import QtQuick.Window 2.3
import "qrc:/"
import "qrc:/Component/Base/"

Page {
    id: imageViewer
    property int spacingToolBar: 5
    property bool calibrationMode: false
    property string imagesource: "" // "image://RealtimeImageProvider/image/" + i.currentFrameNumber//"qrc:/Images/Gallery/test.jpg"
    property bool createCircle: false
    property bool createRectangle: false
    property bool createLine: false
    property bool createText: false
    property bool createDists: false
    property int xMouse
    property int yMouse
    property bool realTimeLine: false
    property int click: 0
    property int sumDist: 0
    property int avgDist: 0
    property int countDist: 0
    property int euclideanDist : 0
    property double pixSize : 76.7959
    property double mag : 1.0
    property double dist : 1.0
    property var textItem: null
    property var shapeList: []
    property bool pixleValue: false
    property color colorIcon: {
        if ( MyStyle.colorStyle === "1" || MyStyle.colorStyle === "2" ) "white"
        else if ( MyStyle.colorStyle === "3" || MyStyle.colorStyle === "4" ) "black"
    }

    anchors.fill: parent
    clip: true
    background: Rectangle{
        color: MyStyle.colorBackground
    }

    function initialize() {
        if (f.fitToScreenActive)
            f.fitToScreen()
    }

    function fitToScreen() {
        f.fitToScreen();
    }

    Flickable {
        id: f
        width: parent.height
        height: parent.height
        anchors.right: parent.right
        contentHeight: iContainer.height;
        contentWidth: iContainer.width;
        property bool fitToScreenActive: true

        property real minZoom: 0.01;
        property real maxZoom: 8
        onWidthChanged: {
            if (fitToScreenActive)
                fitToScreen();
        }
        onHeightChanged: {
            if (fitToScreenActive)
                fitToScreen();
        }

        Popup{
            id: textPopup
            width: Screen.width/6
            height: columnPopupText.height+Screen.height*0.01481 //16
            padding: Screen.width*0.004166 //8
            background: Rectangle{
                color: MyStyle.colorBackground1
                radius: Screen.width*0.00625 //12
            }
            focus: true
            property string colorText: "white"
            function openPopup(xPopup,yPopup){
                textPopup.x = xPopup
                textPopup.y = yPopup
                open()
            }
            Column{
                id: columnPopupText
                width: parent.width
                spacing: Screen.height*0.0111 //12

                MyTextField{
                    id: textFieldTextImage
                    width: parent.width
                    height: Screen.height*0.03888 //42
                    placeholderText: "متن خود را وارد کنید"
                    focus: true
                    Keys.onReturnPressed: inserttext.btnClicked()
                    Keys.onEnterPressed:  inserttext.btnClicked()
                }

                Row{
                    width: parent.width
                    height: 4*Screen.width*0.004166 //8
                    spacing: Screen.width*0.004166 //8
                    Row{
                        width: parent.width - boxColorText.width - Screen.width*0.004166 //8
                        height: parent.height
                        spacing: Screen.width*0.00208 //4
                        layoutDirection: Qt.RightToLeft
                        Text {
                            id: titleSizeText
                            rightPadding: Screen.width*0.00208 //4
                            text: "سایز متن:"
                            color: MyStyle.colorText
                            font.styleName: "Medium"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        MySlider{
                            id: sliderSizeText
                            from: 10
                            to: 240
                            pointerValue: 120
                            widthSlider: parent.width - titleSizeText.width - Screen.width*0.00104 //2
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    Row{
                        id: boxColorText
                        height: parent.height
                        spacing: Screen.width*0.00208 //4
                        layoutDirection: Qt.RightToLeft
                        Text {
                            rightPadding: Screen.width*0.00208 //4
                            text: "رنگ متن:"
                            color: MyStyle.colorText
                            font.styleName: "Medium"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Rectangle{
                            width: parent.height - Screen.height*0.0074 //8
                            height: parent.height - Screen.height*0.0074 //8
                            color: "white"
                            radius: Screen.width*0.00208 //4
                            border.width: (textPopup.colorText == "white") ? Screen.width*0.00104 /*2*/ : 0
                            border.color: MyStyle.colorPrimary
                            anchors.verticalCenter: parent.verticalCenter
                            MouseArea{
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    textPopup.colorText = "white"
                                }
                            }
                        }
                        Rectangle{
                            width: parent.height - Screen.height*0.0074 //8
                            height: parent.height - Screen.height*0.0074 //8
                            color: "black"
                            radius: Screen.width*0.00208 //4
                            border.width: (textPopup.colorText == "black") ? Screen.width*0.00104 /*2*/ : 0
                            border.color: MyStyle.colorPrimary
                            anchors.verticalCenter: parent.verticalCenter
                            MouseArea{
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    textPopup.colorText = "black"
                                }
                            }
                        }
                    }
                }
                Row{
                    height: Screen.height*0.03888 //42
                    width: parent.width
                    spacing: Screen.width*0.00208 //4
                    layoutDirection: Qt.RightToLeft
                    MyButton{
                        id:inserttext
                        widthButton : parent.width - cancelBtn.width - Screen.width*0.00208 //4
                        heightButton : Screen.height*0.03888 //42
                        textButton : "ثبت"
                        onBtnClicked: {
                            selectArea.createTextFromPopoup()
                            textFieldTextImage.text = null
                            textPopup.close()
                        }
                    }
                    MyButtonSecondary{
                        id: cancelBtn
                        widthButton : Screen.width*0.0625 //120
                        heightButton : Screen.height*0.03888 //42
                        textButton : "بازگشت"
                        colorTextButton: MyStyle.colorErorr
                        borderColorButton: MyStyle.colorErorr
                        hoverColorBorderButton : MyStyle.colorErorrLight
                        hoverColorTextButton: MyStyle.colorErorrLight
                        onBtnClicked: {
                            textFieldTextImage.text = null
                            textPopup.close()
                        }
                    }
                }
            }
        }



        Component {
            id: circle;
            Rectangle {
                property string type: "circle"
                color: "transparent";
                border.color: "white"
                border.width: 2/i.scale
                radius: width/2
            }
        }

        Component {
            id: textcom;
            Label {
                property string type: "text"
                color: MyStyle.colorText
                text: "نمونه"
                font.styleName: "Medium"
                font.pointSize: Screen.width*0.00625 //12
            }
        }

        Component {
            id: rect;
            Rectangle {
                property string type: "rect"
                color: "transparent";
                border.color: "white"
                border.width: 2/i.scale
            }
        }

        Component {
            id:line
            Shape {
                property string type: "line"
                property int startx;
                property int starty;
                property int endx;
                property int endy;

                ShapePath {
                    strokeColor: "red"
                    strokeWidth: 2/i.scale
                    strokeStyle: ShapePath.DashLine
                    capStyle : ShapePath.SquareCap
                    startX: startx
                    startY: starty
                    PathLine { x: endx; y: endy }
                }
            }
        }

        Component {
            id : textLine
            Text {
                font.styleName: "Medium"
                font.pointSize: Screen.width*0.01666 //32
                color: "blue"
            }
        }

        Item {
            id: iContainer
            width: Math.max(i.width * i.scale, f.width)
            height: Math.max(i.height * i.scale, f.height)

            Image {
                id: i
                property real dpi : 500;
                property real prevScale: 1.0;
                property int mousex
                property int mousey
                cache: false

                smooth: f.moving
                source: imagesource
                anchors.centerIn: parent
                transformOrigin: Item.Center
                onScaleChanged: {
                    if ((width * scale) > f.width) {
                        var xoff = (mousex  + f.contentX) * scale / prevScale;
                        f.contentX = xoff - mousex
                    }
                    if ((height * scale) > f.height) {
                        var yoff = (mousey + f.contentY) * scale / prevScale;
                        f.contentY = yoff - mousey
                    }
                    prevScale=scale;
                }
                MouseArea {
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    property Rectangle rectItem : null;
                    property Rectangle circleItem : null;
                    property Shape lineItem : null;
                    hoverEnabled : true

                    property int basex;
                    property int basey;

                    id: selectArea;
                    anchors.fill: parent;
                    function createTextFromPopoup(){
                        textItem=textcom.createObject (selectArea,{"x" : xMouse,"y" : yMouse, "text" : textFieldTextImage.text, "font.pointSize" : sliderSizeText.pointerValue, "color": textPopup.colorText});
                        shapeList.push(textItem);
                    }

                    onPressed:{

                        if(createDists) {
                            realTimeLine = true
                            lineItem=line.createObject (selectArea,{'startx':mouse.x,'starty':mouse.y,'endx':mouse.x,'endy':mouse.y})
                            shapeList.push(lineItem)
                        }
                    }

                    onReleased:{
                        realTimeLine = false
                        lineItem.endx=mouse.x
                        lineItem.endy=mouse.y

                        euclideanDist = Math.round(Math.sqrt(Math.pow((lineItem.startx-lineItem.endx) , 2) + Math.pow((lineItem.starty-lineItem.endy) , 2)))
                        dist = Math.round(pixSize*euclideanDist)
                        textItem = textLine.createObject(selectArea , {"text" : dist + " um" , "x" : (lineItem.startx+lineItem.endx)/2  , "y" : (lineItem.starty+lineItem.endy)/2 })
                        shapeList.push(textItem)
                        sumDist += dist
                        countDist++
                    }

                    onClicked: {
                        if ((createCircle) || (createLine) || (createText) || (createDists) ) {
                            f.interactive = false;
                        } else {
                            f.interactive=true
                        }

                        if (mouse.button === Qt.RightButton) {
                            if (createRectangle) {
                                click++
                                if (click === 1) {
                                    rectItem = rect.createObject(selectArea, {"x" : mouse.x,"y" : mouse.y});
                                    basex=rectItem.x
                                    basey=rectItem.y
                                    shapeList.push(rectItem);
                                    ImageProcessingProvider.setPointTL(rectItem.x , rectItem.y)
                                } else if (click === 2) {
                                    rectItem.width = (Math.abs(mouse.x - basex));
                                    rectItem.height = (Math.abs(mouse.y - basey));
                                    rectItem.x = Math.min(mouse.x,basex);
                                    rectItem.y = Math.min(mouse.y,basey);
                                    click = 0
                                }
                            }
                        } else if (mouse.button === Qt.LeftButton) {
                            if(createCircle) {
                                circleItem = circle.createObject (selectArea, {"x" : mouse.x,"y" : mouse.y});
                                basex=circleItem.x
                                basey=circleItem.y
                                shapeList.push(circleItem);
                            } else if(createLine) {
                                lineItem=line.createObject (selectArea,{'startx':mouse.x,'starty':mouse.y,'endx':mouse.x,'endy':mouse.y});
                                shapeList.push(lineItem);
                            } else if(createText) {
                                textPopup.openPopup(mouse.x*i.scale - textPopup.width/2 ,mouse.y*i.scale - textPopup.height - 8)
                                xMouse = mouse.x
                                yMouse = mouse.y
                                createText = false
                            }
                        }
                    }

                    onPositionChanged: {
                        if(mouse.x*i.scale-f.contentX+1 >0 && mouse.y*i.scale-f.contentY+1>0 &&
                                mouse.x*i.scale-f.contentX-1<Math.min(f.width,i.scale*i.width) && mouse.y*i.scale-f.contentY-1<Math.min(f.height,i.scale*i.height)){
                            if (createCircle) {
                                circleItem.width = Math.abs(mouse.x - basex);
                                circleItem.height = Math.abs (mouse.y - basey);
                                circleItem.width = Math.max (circleItem.width,circleItem.height);
                                circleItem.height=circleItem.width;
                                circleItem.x = Math.min(mouse.x,basex);
                                circleItem.y = Math.min(mouse.y,basey);
                            }
                            else if (createLine) {
                                lineItem.endx=mouse.x
                                lineItem.endy=mouse.y
                            }
                            else if (createText) {
                                textItem.x=mouse.x
                                textItem.y=mouse.y
                            }
                            else if(createDists) {
                                if (realTimeLine) {
                                    lineItem.endx=mouse.x
                                    lineItem.endy=mouse.y
                                }
                            }
                        }


                        xMouse = mouse.x
                        yMouse = mouse.y
                        let xAct = Math.floor(xMouse*pixSize)
                        let yAct = Math.floor(yMouse*pixSize)
//                        let val = (pixleValue) ? ImageProcessingProvider.getPixleValue(xMouse,yMouse) : "-"
                        location.text = "Xact : " + xAct + " mm\n" + "Yact : " + yAct + " mm\n" + "Xpic : " + xMouse + "\n" + "Ypic : " + yMouse + "\n" /*+ "Val : " + val*/

                    }
                    onWheel: {
                        i.mousex=wheel.x*i.scale-f.contentX
                        i.mousey=wheel.y*i.scale-f.contentY
                        if (wheel.angleDelta.y < 0) f.zoomOut();
                        else {
                            f.zoomIn();
                            i.mousex=wheel.x*i.scale-f.contentX
                            i.mousey=wheel.y*i.scale-f.contentY
                        }
                    }
                }
            }
        }

        function fitToScreen() {
            var s = Math.min(f.width / i.width, f.height / i.height, 1)
            i.scale = s;
            f.minZoom = s;
            i.prevScale = scale
            fitToScreenActive=true;
            f.returnToBounds();
        }

        function zoomIn() {
            if (i.scale+0.1/*zoomstep.value*0.01*/<f.maxZoom)
                i.scale+=(0.1/*zoomstep.value*0.01*/)
            else
                i.scale=f.maxZoom
            f.returnToBounds();
            fitToScreenActive=false;
            f.returnToBounds();
        }

        function zoomOut() {
            if (i.scale-0.1/*zoomstep.value*0.01*/>f.minZoom)
                i.scale-=(0.1/*zoomstep.value*0.01*/)
            else
                i.scale=f.minZoom;
            f.returnToBounds();
            fitToScreenActive=false;
            f.returnToBounds();
        }

        function zoomFull() {
            i.scale=1;
            fitToScreenActive=false;
            f.returnToBounds();
        }

        ScrollIndicator.vertical: ScrollIndicator { }
        ScrollIndicator.horizontal: ScrollIndicator { }

    }

    ToolBar {
        height: parent.height
        width: Screen.width*0.05208 //100
        anchors.left: parent.left
        hoverEnabled: true
        background: Rectangle {
            color: MyStyle.colorBackground
            border.color: MyStyle.colorBackground1
        }

        ColumnLayout {
            anchors{
                centerIn: parent
            }

            spacing: spacingToolBar
            Label{
                Layout.alignment : Qt.AlignHCenter
                id:zoomlabel
                color:
                    if ( MyStyle.colorStyle === "1" || MyStyle.colorStyle === "2" ) "white"
                    else if ( MyStyle.colorStyle === "3" || MyStyle.colorStyle === "4" ) "black"
                text:(i.scale*100).toFixed(0) + "%"
            }

            ToolButton {
                Layout.alignment : Qt.AlignHCenter
                icon.source: "qrc:/icons/zoom-out.svg"
                icon.color: colorIcon
                ToolTip.visible: hovered
                ToolTip.text: "کوچک‌نمایی"
                onClicked : {
                    f.zoomOut()
                    createCircle = false
                    createRectangle = false
                    createLine = false
                    createText = false
                    createDists = false
                    avrageDists.visible = false
                    sumDist = 0
                    avgDist = 0
                    countDist = 0
                }
            }
            ToolButton {
                Layout.alignment : Qt.AlignHCenter
                icon.source: "qrc:/icons/zoom-in.svg"
                icon.color: colorIcon
                ToolTip.visible: hovered
                ToolTip.text: "بزرگ‌نمایی"
                onClicked: {
                    f.zoomIn();
                    createCircle = false
                    createRectangle = false
                    createLine = false
                    createText = false
                    createDists = false
                    avrageDists.visible = false
                    sumDist = 0
                    avgDist = 0
                    countDist = 0
                }
            }

            ToolButton {
                Layout.alignment : Qt.AlignHCenter
                icon.source: "qrc:/icons/actual.svg"
                icon.color: colorIcon
                ToolTip.visible: hovered
                ToolTip.text: "اندازه واقعی"
                onClicked: {
                    f.zoomFull();
                    createCircle = false
                    createRectangle = false
                    createLine = false
                    createText = false
                    createDists = false
                    avrageDists.visible = false
                    sumDist = 0
                    avgDist = 0
                    countDist = 0
                }
            }
            ToolButton {
                Layout.alignment : Qt.AlignHCenter
                icon.source: "qrc:/icons/fittoscreen.svg"
                icon.color: colorIcon
                ToolTip.visible: hovered
                ToolTip.text: "اندازه صفحه نمایش"
                onClicked: {
                    f.fitToScreen();
                    createCircle = false
                    createRectangle = false
                    createLine = false
                    createText = false
                    createDists = false
                    avrageDists.visible = false
                    sumDist = 0
                    avgDist = 0
                    countDist = 0
                }
            }
            ToolButton {
                Layout.alignment : Qt.AlignHCenter
                icon.source: "qrc:/icons/undo.svg"
                icon.color: colorIcon
                ToolTip.visible: hovered
                ToolTip.text: "برگشتن"
                onClicked: {
                    if(shapeList.length>0){
                        shapeList[shapeList.length -1].destroy();
                        shapeList.splice(shapeList.length -1,1);
                        createCircle = false
                        createRectangle = false
                        createLine = false
                        createText = false
                        createDists = false
                        avrageDists.visible = false
                        sumDist = 0
                        avgDist = 0
                        countDist = 0
                    }
                }
            }

            ToolButton {
                Layout.alignment : Qt.AlignHCenter
                icon.source: "qrc:/icons/clearAll.svg"
                icon.color: colorIcon
                ToolTip.visible: hovered
                ToolTip.text: "پاک کردن همه"
                onClicked: {
                    for (var i = 0; i < shapeList.length; i++)
                        shapeList[i].destroy();
                    shapeList = [];
                    createCircle = false
                    createRectangle = false
                    createLine = false
                    createText = false
                    createDists = false
                    avrageDists.visible = false
                    sumDist = 0
                    avgDist = 0
                    countDist = 0
                }
            }

            ToolButton {
                Layout.alignment : Qt.AlignHCenter
                icon.source: "qrc:/icons/line.svg"
                icon.color: colorIcon
                visible: false
                ToolTip.visible: hovered
                ToolTip.text: "خط"
                onClicked: {
                    createCircle = false
                    createRectangle = false
                    createLine = true
                    createText = false
                    createDists = false
                    avrageDists.visible = false
                    sumDist = 0
                    avgDist = 0
                    countDist = 0
                }
            }

            ToolButton {
                Layout.alignment : Qt.AlignHCenter
                icon.source: "qrc:/icons/circle.svg"
                icon.color: colorIcon
                visible: false
                ToolTip.visible: hovered
                ToolTip.text: "دایره"
                onClicked: {
                    createCircle = true
                    createRectangle = false
                    createLine = false
                    createText = false
                    createDists = false
                    avrageDists.visible = false
                    sumDist = 0
                    avgDist = 0
                    countDist = 0
                }
            }

            ToolButton {
                Layout.alignment : Qt.AlignHCenter
                icon.source: "qrc:/icons/rectangle.svg"
                icon.color: colorIcon
                ToolTip.visible: hovered
                visible: false
                ToolTip.text: "مستطیل"
                onClicked: {
                    createCircle = false
                    createRectangle = true
                    createLine = false
                    createText = false
                    createDists = false
                    avrageDists.visible = false
                    sumDist = 0
                    avgDist = 0
                    countDist = 0
                    click = 0
                }
            }

            ToolButton {
                Layout.alignment : Qt.AlignHCenter
                icon.source: "qrc:/icons/text.svg"
                icon.color: colorIcon
                ToolTip.visible: hovered
                ToolTip.text: "متن"
                onClicked: {
                    createCircle = false
                    createRectangle = false
                    createLine = false
                    createText = true
                    createDists = false
                    avrageDists.visible = false
                    sumDist = 0
                    avgDist = 0
                    countDist = 0
                }
            }

            ToolButton {
                Layout.alignment : Qt.AlignHCenter
                icon.source: "qrc:/icons/cursorSlider.svg"
                icon.color: colorIcon
                ToolTip.visible: hovered
                ToolTip.text: "میانگین فواصل"
                onClicked: {
                    createCircle = false
                    createRectangle = false
                    createLine = false
                    createText = false
                    createDists = true
                    avrageDists.visible = true
                    sumDist = 0
                    avgDist = 0
                    countDist = 0
                    avrageDists.text = avgDist
                }
            }

            Text{
                id: avrageDists
                Layout.alignment : Qt.AlignHCenter
                visible : false
                color: "white"
                width: parent.width
                height: Screen.height*0.03888 //42
            }

            MyButton{
                visible : avrageDists.visible
                Layout.alignment : Qt.AlignHCenter
                disableButton : countDist === 0
                widthButton : Screen.width*0.0125 //24
                heightButton : Screen.height*0.02222 //24
                textButton : ""
                sourceIcon : "qrc:/icons/plus-circle.svg"
                onBtnClicked: {
                    avgDist = sumDist/countDist
                    avrageDists.text = avgDist
                }
            }

            Text{
                id : location
                Layout.alignment : Qt.AlignHCenter
                visible : true
                color: "white"
                width: parent.width
                height: Screen.height*0.03888 //42
                font.pointSize: Screen.width*0.00208*2 //8
                text: "Xact : " + "-\n" + "Yact : " + "-\n"  + "Xpic : " + "-" + "\n" + "Ypic : " + "-" + "\n" /*+ "Val : " + "-"*/
            }
        }
    }
}
