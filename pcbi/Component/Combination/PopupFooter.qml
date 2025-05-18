import QtQuick 2.9
import QtQuick.Controls 2.5
import "qrc:/"
import "qrc:/Component/Base"
import QtQuick.Window 2.3

Popup{
    id: popup
    anchors.centerIn: parent
    focus: true
    modal: true
    height: columnContent.height
    width: Screen.width*0.2239 //430
    padding: 0
    //    closePolicy: Popup.NoAutoClose
    background: Rectangle{
        color: MyStyle.colorBackground1
        radius: Screen.width*0.00625 //12
    }
    Component.onCompleted: {
        ImageProcessingProvider.setIsVoltageInFooter(true)
        ImageProcessingProvider.setIsCurrentInFooter(true)
        ImageProcessingProvider.setIsGainInFooter(true)
        ImageProcessingProvider.setIsExpuserInFooter(true)
    }
    Column{
        id: columnContent
        width: parent.width
        spacing: Screen.width*0.00833 //16
        padding: Screen.width*0.00833 //16
        Row{
            height: Screen.height*0.0333 //36
            width: parent.width-parent.padding*2
            layoutDirection: Qt.RightToLeft
            spacing: Screen.width*0.00625 //12
            MyButton{
                id :bgBack
                widthButton: parent.height
                heightButton: parent.height
                radiusButton : Screen.width*0.00625 //12
                sourceIcon : "qrc:/icons/back.svg"
                anchors.verticalCenter: parent.verticalCenter
                onBtnClicked: popup.close()
            }
            Text {
                id: idTextTitlePopup
                text: "تنظیم فوتر"
                font.pixelSize: Screen.width*0.01041 //20
                font.styleName: "Bold"
                color: MyStyle.colorText
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        Rectangle{
            width: parent.width-parent.padding*2
            height: 1 + Screen.height*0.000925 //1
            color: MyStyle.colorPrimary
        }
        Text {
            width: parent.width-parent.padding*2
            horizontalAlignment: Text.AlignRight
            text: "ویژگیهای مورد نظر را انتخاب نمایید:"
            color: MyStyle.colorText
        }
        Rectangle{
            width: parent.width-parent.padding*2
            height: Screen.width*0.105
            color: MyStyle.colorBackground
            Column{
                anchors.right: parent.right
                width: parent.width/4
                spacing: Screen.width*0.004166 //8
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox {
                        checked: true
                        onCheckStateChanged: ImageProcessingProvider.setIsLabelInFooter(checked)
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "برچسب"
                        font.pointSize: Screen.width*0.0057 //11
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox {
                        checked: true
                        tristate: true
                        checkState: Qt.Unchecked//allChildrenChecked ? Qt.Checked : anyChildChecked ? Qt.PartiallyChecked : Qt.Unchecked

                        nextCheckState: function() {
                            if (checkState === Qt.Checked){
                                ImageProcessingProvider.setIsVoltageInFooter(false)
                                return Qt.Unchecked
                            }
                            else
                            {
                                ImageProcessingProvider.setIsVoltageInFooter(true)
                                return Qt.Checked
                            }
                        }
                    }

                    Text {
                        width: Screen.width*0.08333 //160
                        text: "ولتاژ"
                        font.pointSize: Screen.width*0.0057 //11
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox {
                        tristate: true
                        checked: true
                        checkState: Qt.Unchecked//allChildrenChecked ? Qt.Checked : anyChildChecked ? Qt.PartiallyChecked : Qt.Unchecked

                        nextCheckState: function() {
                            if (checkState === Qt.Checked){
                                ImageProcessingProvider.setIsCurrentInFooter(false)
                                return Qt.Unchecked
                            }
                            else
                            {
                                ImageProcessingProvider.setIsCurrentInFooter(true)
                                return Qt.Checked
                            }
                        }
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "جریان"
                        font.pointSize: Screen.width*0.0057 //11
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox {
                        checked: true
                        tristate: true
                        checkState: Qt.Unchecked//allChildrenChecked ? Qt.Checked : anyChildChecked ? Qt.PartiallyChecked : Qt.Unchecked

                        nextCheckState: function() {
                            if (checkState === Qt.Checked){
                                ImageProcessingProvider.setIsGainInFooter(false)
                                return Qt.Unchecked
                            }
                            else
                            {
                                ImageProcessingProvider.setIsGainInFooter(true)
                                return Qt.Checked
                            }
                        }
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "گین"
                        font.pointSize: Screen.width*0.0057 //11
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Row{
                    layoutDirection: Qt.RightToLeft
                    anchors.right: parent.right
                    CheckBox {
                        checked: true
                        tristate: true
                        checkState: Qt.Unchecked//allChildrenChecked ? Qt.Checked : anyChildChecked ? Qt.PartiallyChecked : Qt.Unchecked

                        nextCheckState: function() {
                            if (checkState === Qt.Checked){
                                ImageProcessingProvider.setIsExpuserInFooter(false)
                                return Qt.Unchecked
                            }
                            else
                            {
                                ImageProcessingProvider.setIsExpuserInFooter(true)
                                return Qt.Checked
                            }
                        }
                    }
                    Text {
                        width: Screen.width*0.08333 //160
                        text: "زمان عکسبرداری"
                        font.pointSize: Screen.width*0.0057 //11
                        color: MyStyle.colorText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }
    }
}

