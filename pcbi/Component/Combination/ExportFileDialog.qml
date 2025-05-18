import QtQuick 2.0
import QtQuick.Dialogs 1.0

FileDialog {
    id: item
    selectFolder : true

    title: selectFolder?"Please choose a folder":"Please choose a file"
    folder: shortcuts.home
//    property string exportPath
    onAccepted: {
//        exportPath = item.fileUrlsurl.toString();
        item.visible = false
    }
    onRejected: {
        item.visible = false
    }
}
