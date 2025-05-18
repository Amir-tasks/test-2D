import QtQuick 2.9
import QtQuick.Window 2.15
import QtQuick.Controls 2.3
import QtQuick.Layouts 1.3
import QtQuick.Controls 1.4 as C1
import "qrc:/Component/Combination"
import "qrc:/Component/Base"
import "qrc:/"
Item {
    id:listCustomerPage
    property int  customer_id

    signal btnAddCustomerClicked()
    signal btnEditeCustomerClicked(int index,var customer)

    property int numberPage: DatabaseHandler.customerGetPagesCount()
    property int currentPage: 1
    property string help_file_path:"file:///usr/share/amf/pcbi/p10x/"+ArmanClass.getPname().toLowerCase()+"/customers.pdf"

    property var customers
    property int access
    readonly property int access_customer_add: 10
    readonly property int access_customer_edit: 11
    readonly property int access_customer_del: 12
    AlertPopupWithAction{
        id: popupDeleteCustomer
        property int index
        anchors.centerIn: parent
        width: Screen.width/6
        height: Screen.height/6
        modal: true
        focus: true
        textAlert: "آیا از حذف مشتری موردنظر مطمئن هستید؟"
        onOkBtnClicked:{
                let errorcode=DatabaseHandler.deleteCustomer(index)
                if(errorcode===-2)          ArmanClass.notify("Error","مشتری دارای پروژه است")
                else if(errorcode===-1)  ArmanClass.notify("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۱۰)")
                else{
                    ArmanClass.notify("Success","حذف مشتری با موفقیت انجام شد!")
                    list.clear()
                    table.updatelist()
                   }
            close();
        }
    }

    Rectangle{
        id:bgPagelistCustomer
        anchors.fill: parent
        color: MyStyle.colorBackground1

        ColumnLayout{
            anchors.fill: parent
            Rectangle{
                id: headerPage
                width: Screen.width*0.93
                height: Screen.height*0.1
                color: "transparent"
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
                            textButton: "افزودن مشتری"
                            sourceIcon: "qrc:/icons/plus.svg"
                            disableButton:((access>>access_customer_add)%2)?0:1
                            anchors.centerIn: parent
                            fontPointSize: Screen.width*0.00625 //12
                            onBtnClicked: btnAddCustomerClicked()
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
                                text: "لیست مشتری‌ها"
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
                                text: "در این صفحه می‌توانید لیست مشخصات مشتری‌ها را مشاهده کنید"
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
                height: Screen.height - Screen.height*0.37037 /*400*/ -64*(10-customers.length)
                color: "transparent"
                C1.TableView {
                    id:table
                    anchors.fill: parent
                    verticalScrollBarPolicy : Qt.ScrollBarAlwaysOff
                    backgroundVisible: false
                    rowDelegate: Rectangle {
                        height: Screen.height*0.05925 //64
                        color:
                            if (MyStyle.colorStyle === "1" || MyStyle.colorStyle === "2") model.row % 2 == 0 ? MyStyle.colorBackground : MyStyle.colorBackgroundTable
                            else if (MyStyle.colorStyle === "3" || MyStyle.colorStyle === "4") model.row% 2 == 0 ? "white" : MyStyle.colorBackgroundTable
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
                    width : Screen.width*0.5208 //1000
                    height : Screen.height*0.9259 //1000
                    model : ListModel{
                        id:list
                    }

                    function updatelist(){
                        customers= DatabaseHandler.customerPagination(listCustomerPage.currentPage)
                        list.clear()
                        for(var p in customers){
                            let data=JSON.parse( customers[p] );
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
                                        width: [bgTable.width-Screen.width*0.04166 /*80*/]*7/48
                                        height: Screen.height*0.037 //40
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "نام"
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
                                        width: [bgTable.width-Screen.width*0.04166 /*80*/]*7/48
                                        height: Screen.height*0.037 //40
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "نام‌خانوادگی"
                                            color: MyStyle.colorText
                                        }
                                        Rectangle{//Divider
                                            width: 1; height: parent.height-Screen.height*0.01481 //16
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            color: "gray"
                                        }
                                    }

                                    Rectangle{
                                        width: [bgTable.width-Screen.width*0.04166 /*80*/]*7/48
                                        height: Screen.height*0.037 //40
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "نام شرکت"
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
                                        width: [bgTable.width-Screen.width*0.04166 /*80*/]*8/48
                                        height: Screen.height*0.037 //40
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "شماره اقتصادی"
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
                                        width: [bgTable.width-Screen.width*0.04166 /*80*/]*7/48
                                        height: Screen.height*0.037 //40
                                        color: MyStyle.colorBackgroundTable
                                        Text {
                                            anchors.centerIn: parent
                                            font.styleName: "Medium"
                                            font.pixelSize: Screen.width*0.00833 //16
                                            text: "شماره تماس"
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
                                        width: [bgTable.width-Screen.width*0.04166 /*80*/]*12/48
                                        height: Screen.height*0.037 //40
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
                                text: (model.index+1)+((listCustomerPage.currentPage-1)*10)
                                font.styleName: "Medium"
                                anchors.centerIn: parent
                                font.pointSize: Screen.width*0.00625 //12
                                color: MyStyle.colorText
                            }
                        }
                    }

                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "firstName"
                        title: "نام"
                        width : [bgTable.width-Screen.width*0.04166 /*80*/]*7/48
                    }

                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "lastName"
                        title: "نام‌خانوادگی"
                        width : [bgTable.width-Screen.width*0.04166 /*80*/]*7/48
                    }

                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "company"
                        title: "نام شرکت"
                        width : [bgTable.width-Screen.width*0.04166 /*80*/]*7/48
                    }

                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "economicId"
                        title: "کد اقتصادی"
                        width : [bgTable.width-Screen.width*0.04166 /*80*/]*8/48
                    }

                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "phone"
                        title: "شماره تماس"
                        width : [bgTable.width-Screen.width*0.04166 /*80*/]*7/48
                    }

                    C1.TableViewColumn{
                        horizontalAlignment: Text.AlignHCenter
                        role: "operation"
                        title: "عملیات"
                        width : [bgTable.width-Screen.width*0.04166 /*80*/]*12/48
                        delegate: Rectangle {
                            implicitHeight: Screen.height*0.037 //40
                            implicitWidth: Screen.width*0.02083 //40
                            color: "transparent"
                            Row{
                                spacing: Screen.width*0.00625 //12
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.horizontalCenter: parent.horizontalCenter
                                MyButton{
                                    textButton: "ویرایش"
                                    direction: "LTR"
                                    sourceIcon: "qrc:/icons/edit-3.svg"
                                    disableButton:((access>>access_customer_edit)%2)?0:1
                                    widthButton: Screen.width*0.0625 //120
                                    heightButton: Screen.height*0.03888 //42
//                                    bgColorButton : MyStyle.colorPrimary
                                    fontPointSize: Screen.width*0.00625 //12
                                    onBtnClicked: {btnEditeCustomerClicked(list.get(styleData.row).id,list.get(model.index) ,list.get(styleData.row).customer_id)
                                    }
                                }
                                MyButton{
                                    textButton: "حذف"
                                    direction: "LTR"
                                    sourceIcon: "qrc:/icons/trash.svg"
                                    disableButton:((access>>access_customer_del))%2?0:1
                                    colorTextButton: disableButton?"gray":MyStyle.colorErorr
                                    widthButton: Screen.width*0.0625 //120
                                    heightButton: Screen.height*0.03888 //42
                                    fontPointSize: Screen.width*0.00625 //12
                                    bgColorButton: "transparent"
                                    borderColorButton: disableButton?"gray":MyStyle.colorErorr
                                    widthBorderButton: Screen.width*0.00104 //2
                                    hoverColorBorderButton : MyStyle.colorErorrLight
                                    hoverColorTextButton: MyStyle.colorErorrLight
                                    hoverColorBgButton: "transparent"
                                    onBtnClicked: {
                                        popupDeleteCustomer.index=list.get(styleData.row).id
                                        popupDeleteCustomer.open()
                                    }
                                }
                            }
                        }
                    }
                }
            }

            NumberPagePaginationTabel{
                anchors.top:bgTable.bottom
                anchors.topMargin: Screen.height*0.04629 /*50*/ +(Screen.height*0.00925 /*10*/ - customers.length)*64
                anchors.horizontalCenter: parent.horizontalCenter

                currentPage: listCustomerPage.currentPage
                numberPage: listCustomerPage.numberPage

                onBtnFirstPageClicked: {
                    listCustomerPage.currentPage = 1
                    table.updatelist()
                }
                onBtnBackCurrentPageClicked: {
                    listCustomerPage.currentPage = listCustomerPage.currentPage-1
                    table.updatelist()
                }
                onBtnNextCurrentPageClicked: {
                    listCustomerPage.currentPage = listCustomerPage.currentPage+1
                    table.updatelist()
                }
                onBtnLastPageClicked: {
                    listCustomerPage.currentPage = listCustomerPage.numberPage
                    table.updatelist()
                }
            }
        }
    }
}
