import QtQuick 2.9
import QtQuick.Window 2.3

Rectangle{

    // we use these properties for size of rectangle that we want to move it
    // by changing z of detector and generator sometimes we have different size of table
    property int rectangleWidth: Screen.width*0.06354/6 //20
    property int rectangleHeight: Screen.height*0.11296/6 //20
    property int xCenterRectangle: width - rectangleWidth/2
    property int yCenterRectangle: rectangleHeight/2

    property int targetX
    property int targetY
    property int targetCenterX
    property int targetCenterY

    property string imagesource: "qrc:/Images/project2/2.jpg"

    signal move(int prevX, int prevY, int x, int y)


    id:desk

    // we get the center of rectangle then calculate the top right point of the rect and assign it to target rectangle
    function movetarget(centerX,centerY){
        movetargetX(centerX)
        movetargetY(centerY)
    }

    function movetargetX(centerX) {
        let x = centerX + rectangleWidth/2

        target.x=x
        graytarget.x = x

        // update the target state
        targetCenterX = centerX
        targetX = x
    }

    function movetargetY(centerY) {
        let y = centerY - rectangleHeight/2

        target.y = y
        graytarget.y = y

        // update the target state
        targetCenterY = centerY
        targetY = y
    }

    function changeSize(width, height) {
        rectangleWidth = width
        rectangleHeight = height
    }

    function changeMagnification(mag) {
        let pre_width = rectangleWidth
        let pre_height = rectangleHeight

        let new_width = (CCUHandler.getImageScale() / mag)
        let new_height = new_width

        rectangleWidth = new_width
        rectangleHeight = new_height

        let delta_x = (pre_width - new_width) / 2
        let delta_y = (pre_height - new_height) / 2
        // movetarget(xCenterRectangle + delta_x, yCenterRectangle + delta_y)


        changeSize(new_width, new_height)

        // at last we invoke movetarget to calculate the
        movetarget(targetCenterX, targetCenterY)
    }

    color:"gray"


    Image {
        id: image
        anchors.fill: parent
        source: imagesource
       // fillMode: Image.PreserveAspectFit
    }

    Rectangle{
        id:graytarget

        x: xCenterRectangle - width/2
        y: yCenterRectangle - height/2
        width: rectangleWidth
        height: rectangleHeight
        border.color: "gainsboro"
        border.width: Screen.width*0.001041 //2
        color: "transparent"
        MouseArea{
            anchors.fill: parent
            drag.target: graytarget
            drag.axis: Drag.XAndYAxis
            drag.minimumX: 0
            drag.minimumY: 0
            drag.maximumX: desk.width-rectangleWidth
            drag.maximumY: desk.height-rectangleHeight
            onReleased:   {
                // hold the previous state in these variables
                let prevX = xCenterRectangle
                let prevY = yCenterRectangle

                let newX = graytarget.x + width/2
                let newY = graytarget.y + height/2

                xCenterRectangle=newX
                yCenterRectangle=newY

                let prevCenterX = targetCenterX
                let prevCenterY = targetCenterY
                targetX = graytarget.x
                targetY = graytarget.y
                targetCenterX = targetX+ rectangleWidth / 2
                targetCenterY = targetY + rectangleHeight / 2

                let newCenterX = targetCenterX
                let newCenterY = targetCenterY

                move(prevCenterX, prevCenterY, newCenterX, newCenterY)


                console.log("+++++++ RELEASSSSSSE:")
                console.log("+++++++ CenterX", newCenterX)
                console.log("+++++++ CenterY", newCenterY)
                console.log("+++++++ Width:", rectangleWidth)
                console.log("+++++++ Height:", rectangleHeight)
            }
        }
    }
    Rectangle{
        id:target
        x: xCenterRectangle - width/2
        y: yCenterRectangle - height/2

        width: rectangleWidth
        height: rectangleHeight
        color: "transparent"
        border.color: "black"
        border.width: Screen.width*0.001041 //2

    }
}
