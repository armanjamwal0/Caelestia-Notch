pragma Singleton
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var palette: fallback
    readonly property var fallback: ({
            surface: "#141318",
            onSurface: "#e6e1e9",
            onSurfaceVariant: "#cac4d0",
            surfaceContainerHighest: "#36343b",
            primary: "#d0bcff",
            onPrimary: "#381e72",
            inversePrimary: "#6750a4",
            primaryContainer: "#4f378b",
            onPrimaryContainer: "#eaddff",
            tertiary: "#efb8c8",
            secondaryContainer: "#4a4458",
            onSecondaryContainer: "#e8def8",
            outline: "#938f99",
            outlineVariant: "#49454f",
            error: "#ffb4ab",
            onError: "#690005",
            errorContainer: "#93000a",
            onErrorContainer: "#ffdad6"
        })
    FileView {
        path: Config.integrated ? Config.stateRoot + "/caelestia/scheme.json" : ""
        watchChanges: true
        printErrors: false
        onPathChanged: root.palette = root.fallback
        onFileChanged: reload()
        onLoaded: {
            const colours = JSON.parse(text()).colours;
            const next = Object.assign({}, root.fallback);
            for (const key in next)
                if (colours?.[key])
                    next[key] = "#" + colours[key].replace(/^#/, "");
            root.palette = next;
        }
    }
}
