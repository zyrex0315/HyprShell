pragma Singleton

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string dir: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/wallpaper`
    readonly property string fallbackPath: `${Quickshell.env("HOME")}/Downloads/Anime.png`
    property string path: ""
    property string queuedPath: ""
    property bool randomPending: false
    readonly property string currentPath: path || fallbackPath
    readonly property string imageSource: currentPath.startsWith("file://") ? currentPath : `file://${currentPath}`
    readonly property string wallpaperDirectory: {
        const slash = currentPath.lastIndexOf("/");
        return slash > 0 ? currentPath.slice(0, slash) : "";
    }

    function random(): void {
        if (wallpapers.status === FolderListModel.Null || wallpapers.status === FolderListModel.Loading) {
            root.randomPending = true;
            return;
        }

        const count = wallpapers.count;
        if (count < 1) {
            console.warn("Wallpaper: no images available to choose from");
            return;
        }

        let selected = Math.floor(Math.random() * count);
        let current = -1;
        for (let i = 0; i < count; i++) {
            if (wallpapers.get(i, "filePath") === root.currentPath) {
                current = i;
                break;
            }
        }
        if (count > 1 && current >= 0) {
            selected = Math.floor(Math.random() * (count - 1));
            if (selected >= current)
                selected++;
        }
        root.set(wallpapers.get(selected, "filePath"));
    }

    function set(path: string): void {
        const selected = path.trim();
        if (selected === "") {
            console.warn("Wallpaper: refusing to set an empty path");
            return;
        }
        root.path = selected;
        if (file.path === "")
            root.queuedPath = selected;
        else
            file.setText(`${selected}\n`);
    }

    IpcHandler {
        target: "wallpaper"

        function open(): void {
            Requests.popout("wallpaper");
        }

        function set(path: string): void {
            root.set(path);
        }

        function random(): void {
            root.random();
        }

        function get(): string {
            return root.path;
        }
    }

    FolderListModel {
        id: wallpapers

        folder: root.wallpaperDirectory ? Qt.resolvedUrl(`file://${root.wallpaperDirectory}`) : ""
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.bmp", "*.gif"]
        showDirs: false
        showFiles: true
        caseSensitive: false

        onStatusChanged: {
            if (!root.randomPending || status === FolderListModel.Null || status === FolderListModel.Loading)
                return;
            root.randomPending = false;
            if (status === FolderListModel.Ready)
                root.random();
            else
                console.warn("Wallpaper: failed to load images for random selection");
        }
    }

    // see Colours: the directory must exist before the watcher is armed
    Process {
        command: ["mkdir", "-p", root.dir]
        running: true
        onExited: {
            file.path = root.dir + "/path.txt";
            if (root.queuedPath !== "") {
                file.setText(`${root.queuedPath}\n`);
                root.queuedPath = "";
            }
        }
    }

    FileView {
        id: file

        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const loaded = text().trim();
            if (loaded !== "")
                root.path = loaded;
        }
        onLoadFailed: error => {
            if (error !== FileViewError.FileNotFound)
                console.warn("Wallpaper: failed to load path:", FileViewError.toString(error));
        }
        onSaveFailed: error => console.warn("Wallpaper: failed to save path:", FileViewError.toString(error))
    }
}
