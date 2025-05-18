import QtQuick 2.15
import QtQuick.Layouts 1.3

GridLayout {
    property var size: [4,2]
    property string rootFolder: "qrc:/Images/project2/"
    property var namesImages: [
        ["1.jpg" , "2.jpg" , "1.jpg" , "1.jpg"],
        ["1.jpg" , "2.jpg" , "1.jpg" , "2.jpg"]
    ]
    rowSpacing: 0
    columnSpacing: 0

    columns: size[0]
    rows: size[1]

    Repeater {
        model: size[0] * size[1]
        Image {
            sourceSize.width: parent.width/size[0]
            sourceSize.height: parent.width/size[0]
            source: rootFolder+namesImages[Math.floor(index/size[0])][index % size[0]]
        }
    }
}
