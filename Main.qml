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
            text: styleManager ? qsTr("Applied style: %1").arg(styleManager.effectiveStyle) : qsTr("Applied style: unknown")
            color: palette.windowText
            opacity: 0.7
            font.pointSize: 10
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

        font.pointSize: 12

        Connections {
            target: button
            function onClicked() {
                console.log("clicked")
                button.text = qsTr("Hello!")
            }
        }
    }
}

