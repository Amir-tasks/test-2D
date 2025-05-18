import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.3
import QtQuick.Layouts 1.3
import QtQuick.Controls 1.4 as C1
import "qrc:/Component/Combination"
import "qrc:/Component/Base"
import "qrc:/"


Item {
    id:listProjectPage

    signal btnAddProjectClicked()
    signal btnShootingClicked(int index)
    signal btnEditeProjectClicked(int index,var project , int customer_id)
    signal btnExportClicked(int index)
    signal btnGalleryClicked(int projectId, var projectName , int projectCurrentPage)
    signal btnAutomaticNamingClicked(int projectId)
    property int numberPage: DatabaseHandler.projectGetPagesCount()
    property int currentPage: 1
    property var projs
    property string help_file_path:"file:///usr/share/amf/pcbi/p10x/"+ArmanClass.getPname().toLowerCase()+"/project.pdf"

    readonly property int access_project_add: 6
    readonly property int access_project_edit: 7
    readonly property int access_project_del: 8
    readonly property int access_project_gallery: 18
    readonly property int access_project_imaging: 19
    property int access


    AlertPopupWithAction{
        property int index
        id: popupDeleteProject
        anchors.centerIn: parent
        width: Screen.width/6
        height: Screen.height/6
        modal: true
        focus: true
        textAlert: "آیا از حذف پروژه موردنظر مطمئن هستید؟"
        onOkBtnClicked:{
            let errorcode=DatabaseHandler.deleteProject(index)
            if(errorcode===-2)  ArmanClass.notify("Error", "قبل از حذف پروژه باید تصاویر داخل آن را حذف نمایید!")
            else if(errorcode===-1)  ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۱۱)")
            else{
                ArmanClass.notify("Success","حذف پروژه با موفقیت انجام شد!")
            numberPage=DatabaseHandler.projectGetPagesCount()
            list.clear()
            table.updatelist()
        }
            close();
    }
    }

    PopupAutomaticNaming{
        id: idPopupAutomaticNaming
        anchors.centerIn: parent
    }

    Rectangle{
        id:bgPagelistProject
        anchors.fill: parent
        color: MyStyle.colorBackground1

        ColumnLayout{
            anchors.fill: parent
            Rectangle{
                id: headerPage
                width: Screen.width*0.93
                height: Screen.height*0.1
                color: MyStyle.colorBackground1
                anchors.top: parent.top
                anchors.left: parent.left

                Row{
                    anchors.fill: parent
                    MyIcon{
                        sourceIcon: "qrc:/icons/help-circle.svg"
                        colorIcon: MyStyle.colorPrimary
                        sizeIcon: Screen.width*0.017
                        anchors.left: parent.left
                        MouseArea{
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Qt.openUrlExternally(help_file_path)
                        }
                    }

                    Rectangle{
                        width: Screen.width*0.125 //240
                        height: parent.height
                        color: "transparent"

                        MyButton{
                            widthButton: Screen.width*0.08333 //160
                            heightButton: Screen.height*0.04629 //50
                            disableButton:((access>>access_project_add)%2)?0:1
                            textButton: "افزودن پروژه"
                            sourceIcon: "qrc:/icons/plus.svg"
                            anchors.centerIn: parent
                            anchors.left: parent.left; anchors.leftMargin: Screen.width*0.0125 //24
                            fontPointSize: Screen.width*0.00625 //12
                            onBtnClicked: btnAddProjectClicked()
                        }
                    }
                    Rectangle{
                        width: parent.width//-Screen.width*0.125 //240
                        height: parent.height
                        color: "transparent"
                        Column{
                            width: parent.width
                            height: title.height+subtitle.height+Screen.height*0.0074 //8
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Screen.height*0.0074 //8
                            Text {
                                id:title
                                width: parent.width
                                anchors{
                                    right: parent.right
                                    rightMargin: Screen.width*0.01875//36
                                }
                                text: "لیست پروژه‌ها"
                                font.pointSize: Screen.width*0.01041 //20
                                font.styleName: "Bold"
                                color: MyStyle.colorText
                            }
                            Text {
                                id:subtitle
                                width: parent.width
                                anchors{
                                    right: parent.right
                                    rightMargin: Screen.width*0.01875//36
                                }
                                text: "در این صفحه می‌توانید لیست مشخصات پروژه‌ها را مشاهده کنید"
                                font.pointSize: Screen.width*0.0052 //10
                                
                                wrapMode : Text.WordWrap
                                color: MyStyle.colorText
                            }
                        }
                    }
                }
            }

            Rectangle{
                id:bgTable
                LayoutMirroring.enabled: true
                LayoutMirroring.childrenInherit: true
                anchors.top: headerPage.bottom
                anchors.horizontalCenter: headerPage.horizontalCenter
                width: (Screen.width)*0.925 - Screen.width*0.02083 //40
                height: Screen.height - Screen.height*0.37037 /*400*/ - 64*(Screen.height*0.00925 /*10*/ - projs.length)
                color: MyStyle.colorBackground1
                radius: Screen.width*0.0333 //64
                C1.TableView {
                    id:table
                    width : (Screen.width)*0.925-Screen.width*0.02083 //40
                    height : Screen.height - Screen.height*0.37037 /*400*/ - 64*(Screen.height*0.00925 /*10*/ - projs.length)
                    verticalScrollBarPolicy : Qt.ScrollBarAlwaysOff
                    backgroundVisible: false
                    rowDelegate: Rectangle {
                        id:tablerow
                        height: Screen.height*0.05925 //64
                        color:
                            if (MyStyle.colorStyle === "1" || MyStyle.colorStyle === "2") model.index % 2 == 0 ? MyStyle.colorBackground : MyStyle.colorBackgroundTable
                            else if (MyStyle.colorStyle === "3" || MyStyle.colorStyle === "4") model.index % 2 == 0 ? "white" : MyStyle.colorBackgroundTable
                        Rectangle{
                            height: 1 + Screen.height*0.000925 //1
                            opacity: 0.3
                            color: MyStyle.colorPrimaryLight
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: parent.width
                        }
                    }

                    itemDelegate: Item {
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.verticalCenter: parent.verticalCenter
                            
                            text: styleData.value
                            font.pixelSize: Screen.width*0.00729 //14
                            color: MyStyle.colorText
                        }
                    }
                    LayoutMirroring.enabled: true
                    model :
                        ListModel{
                        id:list
                    }

                    function updatelist(){
                        projs= DatabaseHandler.projectPagination(listProjectPage.currentPage)
                        list.clear()
                        for(var p in projs){
                            let data=JSON.parse(projs[p]);
                            list.append(data)
                        }
                    }

                    Component.onCompleted: {
                        updatelist()
                    }

                    contentHeader : Component{
                        Column{
                            width: parent.width
                            Rectangle{
                                width: parent.width
                                height: Screen.height*0.037 //40
                                color: MyStyle.colorBackgroundTable
                                Row{
                                    anchors.fill: parent
                                    Rectangle{
                                        width: Screen.width*0.04166 //80
                                        height: Screen.height*0.037 //40
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "ردیف"
                                            color: MyStyle.colorText
                                        }
                                    }

                                    Rectangle{
                                        width: [bgTable.width-Screen.width*0.04166 /*80*/]/8
                                        height: Screen.height*0.037 //40
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "اسم"
                                            color: MyStyle.colorText
                                        }
                                        Rectangle{//Divider
                                            width: 1 + Screen.width*0.00052 //1
                                            height: parent.height - Screen.height*0.01481 //16
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            color: "gray"
                                        }

                                    }

                                    Rectangle{
                                        width: [bgTable.width-Screen.width*0.04166 /*80*/]/8
                                        height: Screen.height*0.037 //40
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "ایجادکننده"
                                            color: MyStyle.colorText
                                        }
                                        Rectangle{//Divider
                                            width: 1 + Screen.width*0.00052 //1
                                            height: parent.height-Screen.height*0.01481 //16
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            color: "gray"
                                        }
                                    }

                                    Rectangle{
                                        width: [bgTable.width-Screen.width*0.04166 /*80*/]/8
                                        height: Screen.height*0.037 //40
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "تاریخ و ساعت"
                                            color: MyStyle.colorText
                                        }
                                        Rectangle{//Divider
                                            width: 1 + Screen.width*0.00052 //1
                                            height: parent.height-Screen.height*0.01481 //16
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            color: "gray"
                                        }
                                    }

                                    Rectangle{
                                        width: [bgTable.width-Screen.width*0.04166 /*80*/]/8
                                        height: Screen.height*0.037 //40
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "مشتری"
                                            color: MyStyle.colorText
                                        }
                                        Rectangle{//Divider
                                            width: 1 + Screen.width*0.00052 //1
                                            height: parent.height-Screen.height*0.01481 //16
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            color: "gray"
                                        }
                                    }

                                    Rectangle{
                                        width: [bgTable.width-Screen.width*0.04166 /*80*/]/8
                                        height: Screen.height*0.037 //40
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "تعدادتصاویر"
                                            color: MyStyle.colorText
                                        }
                                        Rectangle{//Divider
                                            width: 1; height: parent.height-16
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            color: "gray"
                                        }
                                    }

                                    Rectangle{
                                        width: [bgTable.width-80]*3/8
                                        height: 40
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "عملیات"
                                            color: MyStyle.colorText
                                        }
                                        Rectangle{//Divider
                                            width: 1 + Screen.width*0.00052 //1
                                            height: parent.height-Screen.height*0.01481 //16
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            color: "gray"
                                        }
                                    }
                                }
                            }
                            Rectangle{
                                width: parent.width
                                color: "gray"
                                height: 1 + Screen.height*0.000925 //1
                            }
                        }
                    }

                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "number"
                        title: "ردیف"
                        width : Screen.width*0.04166 //80
                        delegate: Rectangle {
                            implicitHeight: Screen.height*0.037 //40
                            implicitWidth: Screen.width*0.04166 //80
                            color: "transparent"
                            Text {
                                text: (model.index+1)+((listProjectPage.currentPage-1)*10)
                                font.styleName: "Medium"
                                anchors.centerIn: parent
                                font.pointSize: Screen.width*0.00625 //12
                                color: MyStyle.colorText
                            }
                        }
                    }

                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "name"
                        title: "اسم"
                        width : [bgTable.width-Screen.width*0.04166 /*80*/]/8

                    }

                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "creator"
                        title: "ایجادکننده"
                        width : [bgTable.width-Screen.width*0.04166 /*80*/]/8
                    }

                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "dateCreated"
                        title: "تاریخ"
                        width : [bgTable.width-Screen.width*0.04166 /*80*/]/8
                    }

                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "customer"
                        title: "مشتری"
                        width : [bgTable.width-Screen.width*0.04166 /*80*/]/8

                    }
                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "imageNumber"
                        title: "تعدادتصاویر"
                        width : [bgTable.width-Screen.width*0.04166 /*80*/]/8
                        delegate: Rectangle {
                            implicitHeight: Screen.width*0.0208 /*40*/
                            implicitWidth: Screen.width*0.04166 /*80*/
                            color: "transparent"
                            Text {
                                text: projectsImageCount()
                                font.styleName: "Medium"
                                anchors.centerIn: parent
                                font.pointSize: Screen.width*0.00615 //11
                                color: MyStyle.colorText
                                function projectsImageCount(){
                                    let n=DatabaseHandler.getCertainProjectsImageCount(list.get(styleData.row).id)
                                    if(n===-1) {
                                        ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۲۴)")
                                        return "---"
                                    }
                                    return n
                            }
                        }
                    }
                    }
                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "operation"
                        title: "عملیات"

                        width : [bgTable.width-Screen.width*0.04166 /*80*/]*3/8
                        delegate: Rectangle {
                            implicitHeight: Screen.height*0.037 //40
                            implicitWidth: Screen.width*0.02083 //40
                            color: "transparent"
                            Row{
                                spacing: Screen.width*0.00625 //12
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.horizontalCenter: parent.horizontalCenter
                                MyButton{
                                    direction: "LTR"
                                    sourceIcon: "qrc:/icons/camera.svg"
                                    textButton: "عکسبرداری"
                                    disableButton:((access>>access_project_imaging)%2)?0:1
                                    widthButton: Screen.width*0.07083 //136
                                    heightButton: Screen.height*0.03888 //42
//                                    bgColorButton : MyStyle.colorPrimary
                                    fontPointSize: Screen.width*0.00625 //12
                                    onBtnClicked:  {
                                        btnShootingClicked(list.get(styleData.row).id)
                                        CCUHandler.cState()
                                        GCUHandler.cState()
                                    }
                                }
                                MyButton{
                                    direction: "LTR"
                                    sourceIcon: "qrc:/icons/edit-3.svg"
                                    textButton: "ویرایش"
                                    disableButton:((access>>access_project_edit)%2)?0:1
                                    widthButton: Screen.width*0.06041 //116
                                    heightButton: Screen.height*0.03888 //42
                                    fontPointSize: Screen.width*0.00625 //12
//                                    bgColorButton: MyStyle.colorPrimary
                                    onBtnClicked: {
                                        btnEditeProjectClicked(list.get(styleData.row).id,list.get(model.index) , list.get(styleData.row).customer_id)
                                    }
                                }
                                MyButton{
                                    direction: "LTR"
                                    sourceIcon: "qrc:/icons/image.svg"
                                    textButton: "گالری"
                                    disableButton:((access>>access_project_gallery)%2)?0:1
                                    widthButton: Screen.width*0.05416 //104
                                    heightButton: Screen.height*0.03888 //42
                                    fontPointSize: Screen.width*0.00625 //12
//                                    bgColorButton: MyStyle.colorPrimary
                                    onBtnClicked: {
                                        btnGalleryClicked(list.get(styleData.row).id, list.get(model.index).name , currentPage)
                                    }
                                }
                                MyButton{
                                    textButton: "حذف"
                                    direction: "LTR"
                                    sourceIcon: "qrc:/icons/trash.svg"
                                    disableButton:((access>>access_project_del)%2)?0:1
                                    colorTextButton: disableButton?"gray":MyStyle.colorErorr
                                    widthButton: Screen.width*0.05416 //104
                                    heightButton: Screen.height*0.03888 //42
                                    fontPointSize: Screen.width*0.00625 //12
                                    bgColorButton: "transparent"
                                    borderColorButton: disableButton?"gray":MyStyle.colorErorr
                                    widthBorderButton: Screen.width*0.00104 //2
                                    hoverColorBgButton: "transparent"
                                    hoverColorBorderButton: MyStyle.colorErorrLight
                                    hoverColorTextButton: MyStyle.colorErorrLight
                                    onBtnClicked: {
                                        popupDeleteProject.index=list.get(styleData.row).id
                                        popupDeleteProject.open()
                                    }
                                }
                            }
                        }
                    }
                }
            }

            NumberPagePaginationTabel{
                id:numberbuttons
                anchors{
                    bottom: parent.bottom
                    horizontalCenter: parent.horizontalCenter
                    bottomMargin: Screen.height*0.1851 //200
                }
                currentPage: listProjectPage.currentPage
                numberPage: listProjectPage.numberPage



                onBtnFirstPageClicked: {
                    listProjectPage.currentPage = 1
                    table.updatelist()
                }
                onBtnBackCurrentPageClicked: {
                    listProjectPage.currentPage = listProjectPage.currentPage-1
                    table.updatelist()
                }
                onBtnNextCurrentPageClicked: {
                    listProjectPage.currentPage = listProjectPage.currentPage+1
                    table.updatelist()
                }
                onBtnLastPageClicked: {
                    listProjectPage.currentPage = listProjectPage.numberPage
                    table.updatelist()
                }
            }
        }
    }
}
