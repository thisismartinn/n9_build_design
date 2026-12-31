import QtQuick 2.0
import com.nokia.meego 2.0

PageStackWindow {
    id: appWindow
    initialPage: mainPage

    Page {
        id: mainPage

        tools: ToolBarLayout {
            ToolIcon {
                iconId: "toolbar-view-menu"
                anchors.right: parent.right
                onClicked: menu.open()
            }
        }

        // com.nokia.meego 2.0 Page has no title: draw a header and anchor the content below it.
        PageHeader { id: header; text: qsTr("Hello N9") }

        Column {
            anchors { left: parent.left; right: parent.right; top: header.bottom; margins: 16 }
            spacing: 16

            Label { text: qsTr("Qt 5 on Harmattan") }
            TextField { width: parent.width; placeholderText: qsTr("Type here") }
            Button { text: qsTr("Say hello"); onClicked: banner.show() }
            Row {
                spacing: 16
                Switch { id: dark }
                Label { text: qsTr("Inverted theme"); anchors.verticalCenter: parent.verticalCenter }
            }
            Button {
                text: qsTr("Open page 2")
                onClicked: pageStack.push(secondPage)
            }
        }

        Binding { target: theme; property: "inverted"; value: dark.checked }

        // Popups are children of the Page, never of a Column. An idle InfoBanner is only scaled to 0
        // and still takes taps, so hide it; it has no z and no margin for your header.
        InfoBanner {
            id: banner
            z: 100
            y: header.height + 8
            visible: scale > 0
            text: qsTr("Hello from Qt ") + Qt.application.version
        }

        Menu {
            id: menu
            MenuLayout {
                MenuItem { text: qsTr("Quit"); onClicked: Qt.quit() }
            }
        }
    }

    Page {
        id: secondPage
        tools: ToolBarLayout {
            ToolIcon {
                iconId: "toolbar-back"
                anchors.left: parent.left
                onClicked: pageStack.pop()
            }
        }
        PageHeader { id: secondHeader; text: qsTr("Page 2") }
        Label {
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 16 }
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("Swipe from any edge to go back home.")
        }
    }
}
