import QtQuick 2.7
import QtQuick.Controls 2.0
import QtQuick.Layouts 1.0
import QtQuick.Shapes 1.12
import "qrc:/"

Page {

    property int spacingToolBar: 10
    property string imagesource: ""

    anchors.fill: parent
    clip:true
    background: Rectangle{
        color: MyStyle.colorBackground
        radius: 8
    }

    function initialize() {
        if (f.fitToScreenActive)
            f.fitToScreen();
    }

    function fitToScreen() {
        f.fitToScreen();
    }

    Flickable {
        id: f
        //enabled: false
        width: parent.height
        height: parent.height
        anchors.right: parent.right
        //    boundsBehavior: Flickable.StopAtBounds
        contentHeight: iContainer.height;
        contentWidth: iContainer.width;
        //   clip: true
        property var shapeList: [];


        property bool fitToScreenActive: true

        property real minZoom: 0.01;
        property real maxZoom: 8

        //          property real zoomStep: 0.1

        onWidthChanged: {
            if (fitToScreenActive)
                fitToScreen();
        }
        onHeightChanged: {
            if (fitToScreenActive)
                fitToScreen();
        }


        Component {
            id: circle;
            Rectangle {
                color: "transparent";
                border.color: "white"
                border.width: 2/i.scale
                radius: width/2
                // opacity: 1;
                anchors {
                    //  top: parent.top;
                    // bottom: parent.bottom;
                }
            }
        }

        Component {
            id: rect;

            Rectangle {
                color: "transparent";
                border.color: "white"
                border.width: 2/i.scale

                // opacity: 1;
                anchors {
                    // top: parent.top;
                    // bottom: parent.bottom;
                }
            }
        }

        Component {
            id:line

            Shape {
                property int startx;
                property int starty;
                property int endx;
                property int endy;
                // property string labeltext;
                // property int labelx;
                // property int labely;

                Label{
                    id:linesize
                    text:(25.4*(Math.sqrt(Math.pow(endx-startx,2)+Math.pow(endy-starty,2)))/i.dpi).toFixed(2) ;
                    x:(startx<endx)?startx:endx
                    y:(startx<endx)?starty:endy
                    color: "white"
                    font.pointSize: 15/i.scale
                    font.italic: true
                    transformOrigin: "TopLeft"
                    rotation: 180*Math.atan((endy-starty)/(endx-startx))/3.1415

                }

                ShapePath {
                    strokeColor: "white"
                    strokeWidth: 2/i.scale
                    strokeStyle: ShapePath.DashLine
                    startX: startx
                    startY: starty
                    PathLine { x: endx; y: endy }
                }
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
                    property Rectangle rectItem : null;
                    property Rectangle circleItem : null;
                    property Shape lineItem : null;
                    property int basex;
                    property int basey;
                    id: selectArea;
                    anchors.fill: parent;
                    propagateComposedEvents: true

                    onPressed: {
                        if ((mouse.modifiers & Qt.ControlModifier) ||
                                (mouse.modifiers & Qt.AltModifier) ||
                                (mouse.modifiers & Qt.ShiftModifier)) {
                            f.interactive=false;

                        }
                        else f.interactive=true;
                        // create a new rectangle at the wanted position
                        if (mouse.modifiers & Qt.ControlModifier) {
                            rectItem = rect.createObject (selectArea, {
                                                              "x" : mouse.x,"y" : mouse.y
                                                          });
                            basex=rectItem.x
                            basey=rectItem.y
                            f.shapeList.push(rectItem);

                        }
                    }

                    onPositionChanged: {
                        //console.error(mouse.x*i.scale-f.contentX + " * " + iContainer.width + " * " + f.contentWidth)
                        if(mouse.x*i.scale-f.contentX+1 >0 && mouse.y*i.scale-f.contentY+1>0 &&
                                mouse.x*i.scale-f.contentX-1<Math.min(f.width,i.scale*i.width) && mouse.y*i.scale-f.contentY-1<Math.min(f.height,i.scale*i.height)){
                            if (mouse.modifiers & Qt.ControlModifier) {
                                rectItem.width = (Math.abs (mouse.x - basex));
                                rectItem.height = (Math.abs (mouse.y - basey));
                                rectItem.x = Math.min(mouse.x,basex);
                                rectItem.y = Math.min(mouse.y,basey);
                            }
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

        ScrollIndicator.vertical: ScrollIndicator { }
        ScrollIndicator.horizontal: ScrollIndicator { }

    }
}
