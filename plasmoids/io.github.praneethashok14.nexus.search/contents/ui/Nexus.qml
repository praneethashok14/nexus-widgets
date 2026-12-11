/*
 * Shared helper for the NEXUS widgets: runs shell commands and starts NEXUS.
 * Every widget ships its own copy of this file (tests/check.sh makes sure they match).
 *
 * SPDX-License-Identifier: MIT
 */
import QtQuick
import org.kde.plasma.plasma5support as P5Support

P5Support.DataSource {
    id: shell

    /** Set when the last NEXUS call failed, so the widget can show it. */
    property string error: ""

    property int serial: 0
    property var callbacks: ({})

    engine: "executable"
    connectedSources: []

    /** Quote a value for sh. */
    function quote(value) {
        return "'" + String(value).replace(/'/g, "'\\''") + "'";
    }

    /** Run a shell command; cb(exitCode, stdout, stderr) is called when it ends. */
    function run(cmd, cb) {
        // The engine treats the same command line as the same source, so tag each run.
        const source = cmd + " #nexus-widget-" + (++serial);
        if (cb) {
            callbacks[source] = cb;
        }
        connectSource(source);
    }

    /** Start NEXUS (or hand the arguments to the running NEXUS) without tying it to plasmashell. */
    function nexus(args) {
        error = "";
        run("command -v nexus >/dev/null 2>&1 || exit 127; setsid -f nexus " + args + " >/dev/null 2>&1 </dev/null",
            (code) => {
                if (code === 127) {
                    shell.error = i18n("NEXUS isn't installed. Install the nexus-hub package.");
                } else if (code !== 0) {
                    shell.error = i18n("Couldn't start NEXUS.");
                }
            });
    }

    onNewData: (source, data) => {
        disconnectSource(source);
        const cb = callbacks[source];
        delete callbacks[source];
        if (cb) {
            cb(data["exit code"], data["stdout"] || "", data["stderr"] || "");
        }
    }
}
