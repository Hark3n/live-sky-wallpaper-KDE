// Shows sky.html as a Plasma wallpaper. Plasma makes one of these for every screen.
import QtCore
import QtQuick
import QtWebEngine
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    readonly property url page: Qt.resolvedUrl("../sky/sky.html")

    // The desktop this wallpaper belongs to knows which part of the screen the panels leave free.
    property Item desktop: null
    readonly property rect free: desktop?.availableScreenRect ?? Qt.rect(0, 0, width, height)

    readonly property var settings: ({
        name: configuration.PlaceName,
        lat: degrees(configuration.Latitude, 90),
        lon: degrees(configuration.Longitude, 180),
        auto: configuration.UseDeviceLocation,
        faintest: configuration.Faintest,
        weather: configuration.Weather,
        lang: configuration.Language,
        panelLeft: margin(free.x),
        panelRight: margin(width - free.x - free.width),
        panelBottom: margin(height - free.y - free.height)
    })

    function degrees(text, limit) {
        const n = parseFloat(String(text).replace(",", "."));
        return Math.abs(n) <= limit ? n : 0;
    }

    function margin(panel) {
        return Math.round(Math.max(0, panel)) + 36;
    }

    function findDesktop() {
        let item = root.parent;
        while (item && item.availableScreenRect === undefined)
            item = item.parent;
        desktop = item;
    }

    // Qt WebEngine 6.14 lets a local page read either local files or the web, but not both. So the page stays
    // local, and its fetch() asks this wallpaper, through a console message, to download for it.
    readonly property string fetchMark: "live-sky-fetch:"
    readonly property var webHosts: ["https://api.open-meteo.com/", "https://eyes.nasa.gov/"]
    readonly property string bridge: `mark => {
        const waiting = {};
        let last = 0;
        window.fetch = url => new Promise((resolve, reject) => {
            waiting[++last] = { resolve, reject };
            console.info(mark + JSON.stringify({ id: last, url: String(url) }));
        });
        window.fetched = (id, ok, body) => {
            const { resolve, reject } = waiting[id] ?? {};
            delete waiting[id];
            if (ok) resolve?.({ text: async () => body, json: async () => JSON.parse(body) });
            else reject?.(new Error("download failed"));
        };
    }`

    function download(id, url) {
        const answer = (ok, body) => view.runJavaScript(`window.fetched?.(${id}, ${ok}, ${JSON.stringify(body)})`);
        if (!webHosts.some(host => url.startsWith(host)))
            return answer(false, "");
        const request = new XMLHttpRequest();
        request.onreadystatechange = () => {
            if (request.readyState === XMLHttpRequest.DONE)
                answer(request.status === 200, request.responseText);
        };
        request.open("GET", url);
        request.send();
    }

    function load() {
        // Runs before the page's own scripts, which read these settings as they start.
        const config = Object.assign({ data: StandardPaths.writableLocation(StandardPaths.GenericDataLocation) + "/live-sky-plasma/data.js" }, settings);
        const script = WebEngine.script();
        script.name = "config";
        script.injectionPoint = WebEngineScript.DocumentCreation;
        script.worldId = WebEngineScript.MainWorld;
        script.sourceCode = `window.CONFIG = ${JSON.stringify(config)}; (${bridge})(${JSON.stringify(fetchMark)});`;
        view.userScripts.collection = [script];
        view.url = page;
    }

    onParentChanged: findDesktop()
    onSettingsChanged: apply.restart()
    Component.onCompleted: {
        findDesktop();
        load();
    }

    // Moving a panel or saving the settings changes several values in a row.
    Timer {
        id: apply
        interval: 300
        onTriggered: view.runJavaScript(`window.setPlace?.(${JSON.stringify(root.settings)})`)
    }

    Rectangle {
        anchors.fill: parent
        color: "#04060d"
    }

    WebEngineView {
        id: view

        property var crashes: []

        anchors.fill: parent
        enabled: false // clicks belong to the desktop
        backgroundColor: "#04060d"
        settings.showScrollBars: false

        onLoadingChanged: info => {
            if (info.status === WebEngineView.LoadSucceededStatus)
                apply.restart(); // settings changed while the page was loading
        }
        onJavaScriptConsoleMessage: (level, message, line, source) => {
            if (message.startsWith(root.fetchMark)) {
                const wanted = JSON.parse(message.slice(root.fetchMark.length));
                root.download(wanted.id, wanted.url);
            } else if (level !== WebEngineView.InfoMessageLevel) {
                console.warn(`Live Sky: ${message} (${source}:${line})`);
            }
        }
        onNavigationRequested: request => {
            if (request.url.toString() !== root.page.toString())
                request.reject();
        }
        onPermissionRequested: permission => {
            // The page asks for the location only if that is switched on in the settings.
            if (permission.permissionType === WebEnginePermission.PermissionType.Geolocation && root.configuration.UseDeviceLocation)
                permission.grant();
            else
                permission.deny();
        }
        // Reload after 2, 4, 8... seconds, and give up after five crashes within ten minutes.
        onRenderProcessTerminated: {
            crashes = crashes.filter(t => Date.now() - t < 600000).concat(Date.now());
            if (crashes.length > 5) {
                console.warn("Live Sky: the page keeps crashing; not reloading it again.");
                return;
            }
            revive.interval = 1000 * 2 ** crashes.length;
            revive.restart();
        }
    }

    Timer {
        id: revive
        onTriggered: {
            root.load();
            view.reload();
        }
    }
}
