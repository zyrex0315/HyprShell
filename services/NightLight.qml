pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Software night-light filter built on Hyprland's native screen_shader.
// Writes a compact #version 300 es fragment shader into XDG_RUNTIME_DIR and
// toggles decoration.screen_shader via hyprctl eval, with no external daemon.
Singleton {
    id: root

    readonly property bool enabled: ShellState.nightLight
    readonly property int temperature: clampTemp(ShellState.nightLightTemp)
    readonly property int minTemp: 2500
    readonly property int maxTemp: 6500
    readonly property string runtimeDir: `${Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"}/x-shell`
    readonly property string shaderPath: `${runtimeDir}/nightlight.frag`
    property bool wasApplied: false
    property bool again: false

    function clampTemp(k: int): int {
        return Math.max(minTemp, Math.min(maxTemp, Math.round(k / 50) * 50));
    }

    // Tanner Helland Kelvin -> normalized RGB multipliers (1.0 red floor)
    function rgbFor(kelvin: int): var {
        const t = Math.max(1000, Math.min(40000, kelvin)) / 100.0;
        let r = 255;
        let g = 0;
        let b = 0;
        if (t <= 66) {
            g = 99.4708025861 * Math.log(t) - 161.1195681661;
            b = t <= 19 ? 0 : 138.5177312231 * Math.log(t - 10) - 305.0447927307;
        } else {
            r = 329.698727446 * Math.pow(t - 60, -0.1332047592);
            g = 288.1221695283 * Math.pow(t - 60, -0.0755148492);
            b = 255;
        }
        const cr = Math.max(0, Math.min(255, r)) / 255.0;
        const cg = Math.max(0, Math.min(255, g)) / 255.0;
        const cb = Math.max(0, Math.min(255, b)) / 255.0;
        const peak = Math.max(cr, cg, cb, 0.001);
        return [cr / peak, cg / peak, cb / peak];
    }

    function shaderSource(kelvin: int): string {
        const rgb = rgbFor(kelvin);
        return `#version 300 es\nprecision highp float;\nin vec2 v_texcoord;\nuniform sampler2D tex;\nlayout(location = 0) out vec4 fragColor;\nvoid main() {\n    vec4 pix = texture(tex, v_texcoord);\n    fragColor = vec4(pix.rgb * vec3(${rgb[0].toFixed(4)}, ${rgb[1].toFixed(4)}, ${rgb[2].toFixed(4)}), pix.a);\n}\n`;
    }

    function apply(): void {
        if (!ShellState.ready)
            return;
        if (!enabled && !wasApplied)
            return;
        if (runner.running) {
            again = true;
            return;
        }
        if (enabled) {
            wasApplied = true;
            const src = shaderSource(temperature);
            const lua = `hl.config({ decoration = { screen_shader = ${JSON.stringify(shaderPath)} } })`;
            runner.command = ["sh", "-c", 'mkdir -p "$1" && printf "%s" "$2" > "$3" && hyprctl eval "$4" >/dev/null', "_", runtimeDir, src, shaderPath, lua];
        } else {
            wasApplied = false;
            runner.command = ["hyprctl", "eval", 'hl.config({ decoration = { screen_shader = "[[EMPTY]]" } })'];
        }
        runner.running = true;
    }

    function setEnabled(on: bool): void {
        ShellState.set("nightLight", on);
    }

    function toggle(): void {
        setEnabled(!enabled);
    }

    function setTemperature(k: int): void {
        ShellState.set("nightLightTemp", clampTemp(k));
    }

    onEnabledChanged: apply()
    onTemperatureChanged: {
        if (enabled)
            debounce.restart();
    }

    Connections {
        target: ShellState

        function onReadyChanged(): void {
            if (ShellState.ready && root.enabled)
                root.apply();
        }
    }

    Connections {
        target: Hyprland

        function onRawEvent(event): void {
            if (event.name === "configreloaded" && root.enabled)
                reapply.restart();
        }
    }

    Timer {
        id: debounce

        interval: 60
        onTriggered: root.apply()
    }

    Timer {
        id: reapply

        interval: 150
        onTriggered: root.apply()
    }

    Process {
        id: runner

        onExited: code => {
            if (code !== 0)
                console.warn("NightLight: failed to update screen_shader, code", code);
            if (root.again) {
                root.again = false;
                root.apply();
            }
        }
    }

    IpcHandler {
        target: "nightLight"

        function toggle(): void {
            root.toggle();
        }

        function enable(): void {
            root.setEnabled(true);
        }

        function disable(): void {
            root.setEnabled(false);
        }

        function isEnabled(): bool {
            return root.enabled;
        }

        function setTemperature(kelvin: int): void {
            root.setTemperature(kelvin);
        }

        function temperature(): int {
            return root.temperature;
        }
    }
}
