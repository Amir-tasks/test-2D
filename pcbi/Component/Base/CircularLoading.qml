import QtQuick 2.9
import QtQuick.Window 2.3
import "qrc:/"

Item {
    id: root

    property int size: Screen.width*0.078125 //150
    property int lineWidth: Screen.width*0.0026 //5
    property real value: 0
    property color barColor: MyStyle.colorPrimary
    property color bgColor: "#e0e0e0"
    property int animationDuration: 500
    property real startAngleee
    state: "1"
    width: size
    height: size

    onValueChanged: {
        canvas.degree = value * 360;
    }

    Timer{
        interval: 500
        running: true;
        repeat: true
        triggeredOnStart: true
        onTriggered:{
            if(root.state == 1) root.state = "2"
            else if(root.state == 2) root.state = "3"
            else if(root.state == 3) root.state = "4"
            else if(root.state == 4) root.state = "5"
            else if(root.state == 5) root.state = "6"
            else if(root.state == 6) root.state = "7"
            else if(root.state == 7) root.state = "8"
            else if(root.state == 8) root.state = "1"
        }
    }

    Canvas {
        id: canvas

        property real degree: 0
        property real startAnglee: startAngleee
        anchors.fill: parent
        antialiasing: true

        onDegreeChanged: {
            requestPaint();
        }

        onPaint: {
            var ctx = getContext("2d");

            var x = root.width/2;
            var y = root.height/2;

            var radius = root.size/2 - root.lineWidth
            var startAngle = startAnglee;
            var fullAngle = (Math.PI/180) * (270 + 360);
            var progressAngle = (Math.PI/180) * (270 + degree);

            ctx.reset()

            ctx.lineCap = 'round';
            ctx.lineWidth = root.lineWidth;

            ctx.beginPath();
            ctx.arc(x, y, radius, startAngle, fullAngle);
            ctx.strokeStyle = root.bgColor;
            ctx.stroke();

            ctx.beginPath();
            ctx.arc(x, y, radius, startAngle, progressAngle);
            ctx.strokeStyle = root.barColor;
            ctx.stroke();
        }

        Behavior on degree {
            NumberAnimation {
                duration: root.animationDuration
            }
        }
    }
    states: [
        State {
            name: "1"
            PropertyChanges {target: root ; startAngleee : (Math.PI/180) * 0}
            PropertyChanges {target: root ; value : 0}
        },
        State {
            name: "2"
            PropertyChanges {target: root ; startAngleee : (Math.PI/180) * 0}
            PropertyChanges {target: root ; value : 0.25}
        },
        State {
            name: "3"
            PropertyChanges {target: root ; startAngleee : (Math.PI/180) * 0}
            PropertyChanges {target: root ; value : 0.5}
        },
        State {
            name: "4"
            PropertyChanges {target: root ; startAngleee : (Math.PI/180) * 0}
            PropertyChanges {target: root ; value : 0.25}
        },
        State {
            name: "5"
            PropertyChanges {target: root ; startAngleee : (Math.PI/180) * 0}
            PropertyChanges {target: root ; value : 0.5}
        },
        State {
            name: "6"
            PropertyChanges {target: root ; startAngleee : (Math.PI/180) * 90}
            PropertyChanges {target: root ; value : 0.25}
        },
        State {
            name: "7"
            PropertyChanges {target: root ; startAngleee : (Math.PI/180) * 90}
            PropertyChanges {target: root ; value : 0.5}
        },
        State {
            name: "8"
            PropertyChanges {target: root ; startAngleee : (Math.PI/180) * 180}
            PropertyChanges {target: root ; value : 0.25}
        }
    ]
    transitions: [
        Transition {
            from: "*"
            to: "*"
            PropertyAnimation { property: "canvas" ; duration: 500 ; easing.type: Easing.InOutQuint }
            PropertyAnimation { property: "root" ; duration: 500 ; easing.type: Easing.InOutQuint }
        }
    ]
}
