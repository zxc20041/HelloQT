import QtQuick
import QtQuick.Controls 2.15
import QtQuick.Controls.Material

ApplicationWindow {
    width: 640
    height: 480
    minimumWidth: 360
    minimumHeight: 180
    visible: true
    title: qsTr("Hello World")

    readonly property int themeLight: 0
    readonly property int themeDark: 1
    readonly property int themeSystem: 2
    property int themeMode: themeSystem

    SystemPalette { id: systemPalette }

    onThemeModeChanged: applyTheme()

    Material.theme: themeMode === themeDark
        ? Material.Dark
        : themeMode === themeLight
            ? Material.Light
            : (Qt.styleHints.colorScheme === Qt.Dark ? Material.Dark : Material.Light)

    function applyTheme() {
        if (themeMode === themeLight) {
            palette.window = "#f6f7f9"
            palette.windowText = "#1b1e23"
            palette.base = "#ffffff"
            palette.button = "#e7e9ee"
            palette.buttonText = "#1b1e23"
            palette.highlight = "#3a7bfd"
            palette.highlightedText = "#ffffff"
        } else if (themeMode === themeDark) {
            palette.window = "#1c1f24"
            palette.windowText = "#e6e8eb"
            palette.base = "#242831"
            palette.button = "#2e3340"
            palette.buttonText = "#e6e8eb"
            palette.highlight = "#7aa2ff"
            palette.highlightedText = "#0f1115"
        } else {
            palette.window = systemPalette.window
            palette.windowText = systemPalette.windowText
            palette.base = systemPalette.base
            palette.button = systemPalette.button
            palette.buttonText = systemPalette.buttonText
            palette.highlight = systemPalette.highlight
            palette.highlightedText = systemPalette.highlightedText
        }
    }

    Component.onCompleted: applyTheme()

    Connections {
        target: Qt.styleHints
        function onColorSchemeChanged() {
            if (themeMode === themeSystem) {
                applyTheme()
            }
        }
    }

    Connections {
        target: languageManager
        function onLanguageChanged() {
            if (languageManager.language === "zh_CN") {
                languageSelector.currentIndex = 1
            } else {
                languageSelector.currentIndex = 0
            }
        }
    }

    TextMetrics {
        id: themeLightMetrics
        text: qsTr("Light")
        font: themeSelector.font
    }

    TextMetrics {
        id: themeDarkMetrics
        text: qsTr("Dark")
        font: themeSelector.font
    }

    TextMetrics {
        id: themeSystemMetrics
        text: qsTr("Follow System")
        font: themeSelector.font
    }

    TextMetrics {
        id: styleFusionMetrics
        text: qsTr("Fusion")
        font: styleSelector.font
    }

    TextMetrics {
        id: styleMaterialMetrics
        text: qsTr("Material")
        font: styleSelector.font
    }

    TextMetrics {
        id: languageEnglishMetrics
        text: qsTr("English")
        font: languageSelector.font
    }

    TextMetrics {
        id: languageChineseMetrics
        text: qsTr("Simplified Chinese")
        font: languageSelector.font
    }

    Column {
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.top: parent.top
        anchors.topMargin: 16
        spacing: 8

        Label {
            text: qsTr("Style")
        }

        ComboBox {
            id: styleSelector
            model: [qsTr("Fusion"), qsTr("Material")]
            implicitWidth: Math.max(160, Math.max(styleFusionMetrics.width, styleMaterialMetrics.width) + 36 + (indicator ? indicator.width : 0))
            contentItem: Text {
                text: styleSelector.displayText
                color: styleSelector.palette.buttonText
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                leftPadding: 8
                rightPadding: styleSelector.indicator ? styleSelector.indicator.width + 12 : 8
            }
            background: Rectangle {
                color: styleSelector.palette.button
                radius: 4
                border.color: styleSelector.palette.windowText
                border.width: 1
            }
            delegate: ItemDelegate {
                width: styleSelector.width
                leftPadding: 8
                rightPadding: 8
                text: modelData
                contentItem: Text {
                    text: modelData
                    color: styleSelector.palette.windowText
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
                background: Rectangle {
                    color: highlighted ? styleSelector.palette.highlight : styleSelector.palette.base
                }
            }
            popup: Popup {
                y: styleSelector.height + 4
                width: styleSelector.width
                implicitHeight: contentItem.implicitHeight
                padding: 4
                contentItem: ListView {
                    clip: true
                    implicitHeight: contentHeight
                    model: styleSelector.popup.visible ? styleSelector.delegateModel : null
                    currentIndex: styleSelector.highlightedIndex
                }
                background: Rectangle {
                    color: styleSelector.palette.base
                    border.color: styleSelector.palette.windowText
                    radius: 4
                }
            }
            onActivated: {
                if (styleManager) {
                    styleManager.setStyle(model[currentIndex])
                }
            }
            Component.onCompleted: {
                if (styleManager && styleManager.style === "Material") {
                    currentIndex = 1
                } else {
                    currentIndex = 0
                }
            }
        }

        Label {
            text: qsTr("Restart to apply")
            visible: styleManager && styleManager.restartRequired
            color: palette.windowText
            opacity: 0.7
            font.pointSize: 10
        }

        Label {
            text: qsTr("Theme")
        }

        ComboBox {
            id: themeSelector
            model: [qsTr("Light"), qsTr("Dark"), qsTr("Follow System")]
            currentIndex: themeMode
            implicitWidth: Math.max(160, Math.max(themeLightMetrics.width, Math.max(themeDarkMetrics.width, themeSystemMetrics.width)) + 36 + (indicator ? indicator.width : 0))
            contentItem: Text {
                text: themeSelector.displayText
                color: themeSelector.palette.buttonText
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                leftPadding: 8
                rightPadding: themeSelector.indicator ? themeSelector.indicator.width + 12 : 8
            }
            background: Rectangle {
                color: themeSelector.palette.button
                radius: 4
                border.color: themeSelector.palette.windowText
                border.width: 1
            }
            delegate: ItemDelegate {
                width: themeSelector.width
                leftPadding: 8
                rightPadding: 8
                text: modelData
                contentItem: Text {
                    text: modelData
                    color: themeSelector.palette.windowText
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
                background: Rectangle {
                    color: highlighted ? themeSelector.palette.highlight : themeSelector.palette.base
                }
            }
            popup: Popup {
                y: themeSelector.height + 4
                width: themeSelector.width
                implicitHeight: contentItem.implicitHeight
                padding: 4
                contentItem: ListView {
                    clip: true
                    implicitHeight: contentHeight
                    model: themeSelector.popup.visible ? themeSelector.delegateModel : null
                    currentIndex: themeSelector.highlightedIndex
                }
                background: Rectangle {
                    color: themeSelector.palette.base
                    border.color: themeSelector.palette.windowText
                    radius: 4
                }
            }
            onActivated: themeMode = currentIndex
        }

        Label {
            text: qsTr("Language")
        }

        ComboBox {
            id: languageSelector
            textRole: "text"
            model: [
                { text: qsTr("English"), code: "en_US" },
                { text: qsTr("Simplified Chinese"), code: "zh_CN" }
            ]
            implicitWidth: Math.max(160, Math.max(languageEnglishMetrics.width, languageChineseMetrics.width) + 36 + (indicator ? indicator.width : 0))
            contentItem: Text {
                text: languageSelector.displayText
                color: languageSelector.palette.buttonText
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                leftPadding: 8
                rightPadding: languageSelector.indicator ? languageSelector.indicator.width + 12 : 8
            }
            background: Rectangle {
                color: languageSelector.palette.button
                radius: 4
                border.color: languageSelector.palette.windowText
                border.width: 1
            }
            delegate: ItemDelegate {
                width: languageSelector.width
                leftPadding: 8
                rightPadding: 8
                text: modelData.text
                contentItem: Text {
                    text: modelData.text
                    color: languageSelector.palette.windowText
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
                background: Rectangle {
                    color: highlighted ? languageSelector.palette.highlight : languageSelector.palette.base
                }
            }
            popup: Popup {
                y: languageSelector.height + 4
                width: languageSelector.width
                implicitHeight: contentItem.implicitHeight
                padding: 4
                contentItem: ListView {
                    clip: true
                    implicitHeight: contentHeight
                    model: languageSelector.popup.visible ? languageSelector.delegateModel : null
                    currentIndex: languageSelector.highlightedIndex
                }
                background: Rectangle {
                    color: languageSelector.palette.base
                    border.color: languageSelector.palette.windowText
                    radius: 4
                }
            }
            onActivated: {
                var entry = model[currentIndex]
                if (entry && languageManager) {
                    languageManager.setLanguage(entry.code)
                }
            }
            Component.onCompleted: {
                if (languageManager && languageManager.language === "zh_CN") {
                    currentIndex = 1
                } else {
                    currentIndex = 0
                }
            }
        }
    }

    Button {
        id: button
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        width: 136
        height: 65
        text: qsTr("Button")

        contentItem: Text {
            text: button.text
            color: button.palette.buttonText
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        font.pointSize: 12
        icon.color: button.palette.highlight

        Connections {
            target: button
            function onClicked() {
                console.log("clicked")
                button.text = qsTr("Hello!")
            }
        }
    }
}

