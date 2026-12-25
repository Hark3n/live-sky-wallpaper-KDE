import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "cities.js" as Cities // made from lib/cities.js by the installer

Kirigami.FormLayout {
    id: root
    twinFormLayouts: parentLayout

    property var configDialog // set by Plasma
    property var wallpaperConfiguration // set by Plasma
    property alias formLayout: root
    property alias cfg_PlaceName: placeName.text
    property alias cfg_Latitude: latitude.text
    property alias cfg_Longitude: longitude.text
    property alias cfg_UseDeviceLocation: useDevice.checked
    property alias cfg_Faintest: faintest.value
    property alias cfg_Weather: weather.checked
    property string cfg_Language

    readonly property int fieldWidth: Kirigami.Units.gridUnit * 16

    function plain(text) { // "Sao" finds "São"
        return text.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
    }

    function search(text) {
        const wanted = plain(text.trim()), starts = [], contains = [];
        if (wanted.length >= 2) {
            for (let i = 0; i < Cities.CITIES.length; i += 3) {
                const at = plain(Cities.CITIES[i]).indexOf(wanted);
                if (at >= 0)
                    (at === 0 ? starts : contains).push({ name: Cities.CITIES[i], lat: Cities.CITIES[i + 1], lon: Cities.CITIES[i + 2] });
            }
        }
        // The shortest name is usually the one meant: "York" before "York Town".
        return starts.sort((a, b) => a.name.length - b.name.length).concat(contains).slice(0, 6);
    }

    Kirigami.SearchField {
        id: city
        Kirigami.FormData.label: "Find a city:"
        Layout.preferredWidth: root.fieldWidth
        autoAccept: false
        onTextChanged: results.model = root.search(text)
    }

    ColumnLayout {
        visible: results.count > 0
        spacing: 0
        Repeater {
            id: results
            delegate: QQC2.ItemDelegate {
                required property var modelData
                Layout.preferredWidth: root.fieldWidth
                text: `${modelData.name}  (${modelData.lat}, ${modelData.lon})`
                onClicked: {
                    placeName.text = modelData.name;
                    latitude.text = modelData.lat;
                    longitude.text = modelData.lon;
                    city.clear();
                }
            }
        }
    }

    QQC2.TextField {
        id: placeName
        Kirigami.FormData.label: "Place name:"
        Layout.preferredWidth: root.fieldWidth
    }

    QQC2.TextField {
        id: latitude
        Kirigami.FormData.label: "Latitude (south is -):"
        Layout.preferredWidth: root.fieldWidth
        validator: RegularExpressionValidator { regularExpression: /-?(90([.,]0*)?|[0-8]?\d([.,]\d*)?)/ }
    }

    QQC2.TextField {
        id: longitude
        Kirigami.FormData.label: "Longitude (west is -):"
        Layout.preferredWidth: root.fieldWidth
        validator: RegularExpressionValidator { regularExpression: /-?(180([.,]0*)?|(1[0-7]|\d)?\d([.,]\d*)?)/ }
    }

    QQC2.CheckBox {
        id: useDevice
        text: "Use this computer's location if found"
    }

    Item {
        Kirigami.FormData.isSection: true
    }

    RowLayout {
        Kirigami.FormData.label: "Faintest star you can see:"
        QQC2.Slider {
            id: faintest
            Layout.preferredWidth: root.fieldWidth
            from: 3
            to: 6.5
            stepSize: 0.1
        }
        QQC2.Label {
            text: faintest.value.toFixed(1)
        }
    }

    QQC2.Label {
        text: "About 4.5 in a big city, 6 in the countryside"
        font: Kirigami.Theme.smallFont
        opacity: 0.7
    }

    QQC2.CheckBox {
        id: weather
        text: "Show cloud cover"
    }

    QQC2.Label {
        text: "Sends the location to Open-Meteo, rounded to about 10 km"
        font: Kirigami.Theme.smallFont
        opacity: 0.7
    }

    QQC2.ComboBox {
        Kirigami.FormData.label: "Language:"
        Layout.preferredWidth: root.fieldWidth
        textRole: "text"
        valueRole: "value"
        model: [
            { value: "auto", text: "Same as the system" },
            { value: "en", text: "English" },
            { value: "pt", text: "Português" },
            { value: "es", text: "Español" },
            { value: "fr", text: "Français" },
            { value: "de", text: "Deutsch" },
            { value: "it", text: "Italiano" }
        ]
        currentIndex: Math.max(0, model.findIndex(l => l.value === root.cfg_Language))
        onActivated: root.cfg_Language = currentValue
    }
}
