import QtQuick 2.0
import com.nokia.meego 2.0

PageStackWindow {
    id: appWindow
    initialPage: mainPage

    Page {
        id: mainPage
        title: qsTr("Hello N9")

        tools: ToolBarLayout {
            ToolIcon {
                iconId: "toolbar-view-menu"
                anchors.right: parent.right
                onClicked: menu.open()
            }
        }

        Column {
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
            spacing: 16

            Label { text: qsTr("Qt 5 on Harmattan"); font.pixelSize: 32 }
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

        InfoBanner { id: banner; text: qsTr("Hello from Qt ") + Qt.application.version }

        Menu {
            id: menu
            MenuLayout {
                MenuItem { text: qsTr("Quit"); onClicked: Qt.quit() }
            }
        }
    }

    Page {
        id: secondPage
        title: qsTr("Page 2")
        tools: ToolBarLayout {
            ToolIcon {
                iconId: "toolbar-back"
                anchors.left: parent.left
                onClicked: pageStack.pop()
            }
        }
        Label {
            anchors.centerIn: parent
            text: qsTr("Swipe from any edge to go back home.")
        }
    }
}
