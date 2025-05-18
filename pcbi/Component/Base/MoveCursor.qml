import QtQuick 2.9
import "qrc:/"
import QtQuick.Window 2.3

Item {
    id: item
    width: Screen.width*0.1041 //200
    height: Screen.height*0.1851 //200
    property int cursorWidth: Screen.height*0.0125 //24
    property int cursorHeight: Screen.width*0.02222 //24
    property color cursorColor: MyStyle.colorPrimary

    function limiterOfMovement(x,y){
        if(x === cursorWidth/2 && y === cursorHeight/2) return [(item.width)/2, (item.height)/2]
        if(x < item.width/4 && y < item.height/4 && x<y) return ([x,item.height/3])
        if(x < item.width/4 && y < item.height/4 && x>y) return ([item.width/3,y])

        if(x === item.width-cursorWidth/2 && y === cursorHeight/2) return [(item.width)/2, (item.height)/2]
        if(x > item.width*3/4 && y < item.height/4 && (x-item.width*3/4)<y) return ([item.width*3/4,y])
        if(x < item.width/4 && y < item.height/4 && (x-item.width*3/4)>y) return ([x,item.height/3])

        if(x === cursorWidth/2 && y === item.height - cursorHeight/2) return [(item.width)/2, (item.height)/2]
        if(x < item.width/4 && y < item.height*3/4 && x<(y-item.width*3/4)) return ([item.width/3,y])
        if(x < item.width/4 && y > item.height*3/4 && x>(y-item.width*3/4)) return ([x,item.height*3/4])

        if(x === item.width-cursorWidth/2 && y === item.height - cursorHeight/2) return [(item.width)/2, (item.height)/2]
        if(x > item.width*3/4 && y > item.height*3/4 && (x-item.width*3/4)<(y-item.height*3/4)) return ([item.width*3/4,y])
        if(x > item.width*3/4 && y > item.height*3/4 && (x-item.width*3/4)>(y-item.height*3/4)) return ([x,item.height*3/4])

        else return ([x,y])
    }

    function movements(direction){
        switch(direction) {
          case "up":
            console.log("Up")
            break;
          case "right":
            console.log("Right")
            break;
          case "down":
            console.log("Down")
            break;
          case "left":
            console.log("Left")
            break;
        }
    }

    //arrows
    Image {
        width: Screen.width*0.02222 //24
        height: Screen.height*0.0125 //24
        x: (item.width-width)/2
        y:  0
        source: "qrc:/icons/up.svg"
        opacity: 0.5
    }
    Image {
        width: Screen.width*0.02222 //24
        height: Screen.height*0.0125 //24
        x: item.width-width
        y: (item.height-height)/2
        source: "qrc:/icons/right.svg"
        opacity: 0.5
    }
    Image {
        width: Screen.width*0.02222 //24
        height: Screen.height*0.0125 //24
        x: (item.width-width)/2
        y:  item.height-height
        source: "qrc:/icons/down.svg"
        opacity: 0.5
    }
    Image {
        width: Screen.width*0.02222 //24
        height: Screen.height*0.0125 //24
        x: 0
        y: (item.height-height)/2
        source: "qrc:/icons/left.svg"
        opacity: 0.5
    }

    Rectangle{
        id: cursor
        width: item.cursorWidth
        height: item.cursorHeight
        color: item.cursorColor
        x: (item.width-width)/2
        y: (item.height-height)/2
        radius: width/2
        MouseArea{
            anchors.fill: parent
            drag.target: cursor
            drag.minimumX: 0
            drag.maximumX: item.width-cursor.width
            drag.minimumY: 0
            drag.maximumY: item.height-cursor.height
            drag.axis: Drag.XAndYAxis
            onReleased: {
                cursor.x= (item.width-width)/2
                cursor.y= (item.height-height)/2
            }
            onPositionChanged: {
                let limiter = limiterOfMovement(cursor.x+cursor.width/2, cursor.y+cursor.height/2)
                cursor.x= limiter[0]-cursor.width/2
                cursor.y= limiter[1]-cursor.height/2
                if ( cursor.x < item.width/4 ) movements("left")
                if ( cursor.x > item.width*3/4 ) movements("right")
                if ( cursor.y < item.height/4 ) movements("up")
                if ( cursor.y > item.height*3/4 ) movements("down")
            }
        }
    }
}
