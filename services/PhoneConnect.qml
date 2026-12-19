pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property list<var> devices: []
    property string error: ""
    property string notice: ""
    property bool available: false
    property bool refreshing: false
    property bool busy: false
    property string actionLabel: ""
    readonly property bool mirroring: mirror.running

    function parseDevices(output: string): list<var> {
        const found = [];
        for (const line of output.split("\n")) {
            const match = line.match(/^- (.*): ([a-f0-9]{32})(?: on ([^ ]+))?(?: via ([^(]+))? \(([^)]+)\)$/i);
            if (!match)
                continue;
            const state = match[5].toLowerCase();
            found.push({
                name: match[1],
                id: match[2],
                address: match[3] ?? "",
                transport: (match[4] ?? "").trim(),
                state,
                paired: state.includes("paired"),
                reachable: state.includes("reachable")
            });
        }
        found.sort((a, b) => (b.reachable - a.reachable) || a.name.localeCompare(b.name));
        return found;
    }

    function refresh(): void {
        if (listing.running)
            return;
        refreshing = true;
        listing.running = true;
    }

    function discover(): void {
        run(["kdeconnect-cli", "--refresh"], "Discover devices");
    }

    function validId(id: string): bool {
        return /^[a-f0-9]{32}$/i.test(id);
    }

    function runForDevice(id: string, args: list<string>, label: string): void {
        if (!validId(id)) {
            error = "Invalid KDE Connect device ID";
            return;
        }
        run(["kdeconnect-cli", "--device", id, ...args], label);
    }

    function requestPair(id: string): void {
        runForDevice(id, ["--pair"], "Pair request");
    }

    function unpair(id: string): void {
        runForDevice(id, ["--unpair"], "Unpair");
    }

    function ping(id: string): void {
        runForDevice(id, ["--ping"], "Ping");
    }

    function ring(id: string): void {
        runForDevice(id, ["--ring"], "Ring phone");
    }

    function sendClipboard(id: string): void {
        runForDevice(id, ["--send-clipboard"], "Send clipboard");
    }

    function openKdeConnect(id: string): void {
        if (id !== "" && !validId(id)) {
            error = "Invalid KDE Connect device ID";
            return;
        }
        Quickshell.execDetached(id === "" ? ["kdeconnect-app"] : ["kdeconnect-app", "--device", id]);
    }

    function launchMirror(device): void {
        if (!device || !validId(device.id)) {
            error = "Select a valid KDE Connect device first";
            return;
        }
        if (mirror.running) {
            notice = "scrcpy is already running";
            return;
        }
        error = "";
        notice = "Starting USB scrcpy; authorize USB debugging on the phone";
        mirror.command = [
            "scrcpy",
            "--select-usb",
            "--max-size=1280",
            "--max-fps=60",
            "--video-bit-rate=4M",
            "--video-buffer=0"
        ];
        mirror.running = true;
    }

    function run(command: list<string>, label: string): void {
        if (busy) {
            notice = "Another KDE Connect command is still running";
            return;
        }
        error = "";
        notice = "";
        actionLabel = label;
        busy = true;
        action.command = command;
        action.running = true;
    }

    Process {
        id: listing

        command: ["kdeconnect-cli", "--list-devices"]
        stdout: StdioCollector {
            id: deviceOutput
        }
        stderr: StdioCollector {
            id: listingErrors
        }
        onExited: code => {
            root.refreshing = false;
            if (code === 0) {
                root.devices = root.parseDevices(deviceOutput.text);
                root.available = true;
                root.error = "";
            } else {
                root.available = false;
                root.devices = [];
                root.error = listingErrors.text.trim() || "KDE Connect could not list devices";
            }
        }
    }

    Process {
        id: action

        stdout: StdioCollector {}
        stderr: StdioCollector {
            id: actionErrors
        }
        onExited: code => {
            root.busy = false;
            if (code === 0) {
                root.notice = `${root.actionLabel} complete`;
                root.error = "";
                settle.start();
            } else {
                root.error = actionErrors.text.trim() || `${root.actionLabel} failed (exit ${code})`;
            }
        }
    }

    Process {
        id: mirror

        stderr: StdioCollector {
            id: mirrorErrors
        }
        onExited: code => {
            if (code === 0) {
                root.notice = "scrcpy closed";
            } else {
                const details = mirrorErrors.text.trim();
                root.error = /could not find any ADB device over USB|no ADB device over USB/i.test(details)
                    ? "ADB device not connected"
                    : details || `scrcpy failed (exit ${code}); connect one phone over USB and authorize USB debugging`;
                root.notice = "";
            }
        }
    }

    Timer {
        id: settle

        interval: 1200
        onTriggered: root.refresh()
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Component.onCompleted: refresh()
}
