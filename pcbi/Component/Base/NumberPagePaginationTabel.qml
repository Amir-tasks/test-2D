import QtQuick 2.0
import QtQuick.Layouts 1.3
import "qrc:/"
import "qrc:/Component/Base"
import QtQuick.Window 2.12

Row{
    layoutDirection: Qt.RightToLeft

    property int currentPage
    property int numberPage

    signal btnFirstPageClicked()
    signal btnBackCurrentPageClicked()
    signal btnNextCurrentPageClicked()
    signal btnLastPageClicked()



    spacing: Screen.width*0.01875 //36

    MyButton{
        id: btnFirstPage
        visible: (currentPage === 1) ? false : true
        textButton: "1"
        colorTextButton: MyStyle.colorPrimary
        widthButton: Screen.width*0.021875 //42
        heightButton: Screen.height*0.03888 //42
        fontPointSize: Screen.width*0.00625 //12
        bgColorButton: "transparent"
        borderColorButton: MyStyle.colorPrimary
        widthBorderButton: Screen.width*0.00104 //2
        hoverColorBorderButton : MyStyle.colorPrimaryLight
        hoverColorTextButton: MyStyle.colorPrimaryLight
        hoverColorBgButton: "transparent"
        onBtnClicked: {
            currentPage = 1
            btnFirstPageClicked()
        }
    }

    Text {
        visible: (currentPage-1 >= 3) ? true : false
        text: "..."
        color: MyStyle.colorPrimary
        font.pixelSize: Screen.width*0.010416 //20
        font.styleName: "Bold"
        anchors.verticalCenter: parent.verticalCenter
    }

    MyButton{
        id: btnBackCurrentPage
        visible: (currentPage-1 >= 2) ? true : false
        textButton: currentPage-1
        colorTextButton: MyStyle.colorPrimary
        widthButton: Screen.width*0.021875 //42
        heightButton: Screen.height*0.03888 //42
        fontPointSize: Screen.width*0.00625 //12
        bgColorButton: "transparent"
        borderColorButton: MyStyle.colorPrimary
        widthBorderButton: Screen.width*0.00104 //2
        hoverColorBorderButton : MyStyle.colorPrimaryLight
        hoverColorTextButton: MyStyle.colorPrimaryLight
        hoverColorBgButton: "transparent"
        onBtnClicked: {
            currentPage--
            btnBackCurrentPageClicked()
        }
    }

    MyButton{
        id: btnCurrentPage
        textButton: currentPage
        colorTextButton: "white"
        widthButton: Screen.width*0.021875 //42
        heightButton: Screen.height*0.03888 //42
        fontPointSize: Screen.width*0.00625 //12
        bgColorButton: MyStyle.colorPrimary
        hoverColorTextButton: "white"
        hoverColorBgButton: MyStyle.colorPrimaryLight
        //        onBtnClicked: btnCurrentPageClicked()
    }

    MyButton{
        id: btnNextCurrentPage
        visible: (currentPage+2 <= numberPage) ? true : false
        textButton: currentPage+1
        colorTextButton: MyStyle.colorPrimary
        widthButton: Screen.width*0.021875 //42
        heightButton: Screen.height*0.03888 //42
        fontPointSize: Screen.width*0.00625 //12
        bgColorButton: "transparent"
        borderColorButton: MyStyle.colorPrimary
        widthBorderButton: Screen.width*0.00104 //2
        hoverColorBorderButton : MyStyle.colorPrimaryLight
        hoverColorTextButton: MyStyle.colorPrimaryLight
        hoverColorBgButton: "transparent"
        onBtnClicked: {
            currentPage++
            btnNextCurrentPageClicked()
        }
    }

    Text {
        visible: (currentPage+3 <= numberPage) ? true : false
        text: "..."
        color: MyStyle.colorPrimary
        font.pixelSize: Screen.width*0.010416 //20
        font.styleName: "Bold"
        anchors.verticalCenter: parent.verticalCenter
    }

    MyButton{
        id: btnLastPage
        visible: ( currentPage === numberPage) ? false : true
        textButton: numberPage
        colorTextButton: MyStyle.colorPrimary
        widthButton: Screen.width*0.021875 //42
        heightButton: Screen.height*0.03888 //42
        fontPointSize: Screen.width*0.00625 //12
        bgColorButton: "transparent"
        borderColorButton: MyStyle.colorPrimary
        widthBorderButton: Screen.width*0.00104 //2
        hoverColorBorderButton : MyStyle.colorPrimaryLight
        hoverColorTextButton: MyStyle.colorPrimaryLight
        hoverColorBgButton: "transparent"
        onBtnClicked: {
            currentPage= numberPage
            btnLastPageClicked()
        }
    }
}

