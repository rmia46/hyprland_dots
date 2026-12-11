import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    readonly property string runtimeDir: Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"
    readonly property string homeDir: Quickshell.env("HOME") || "/home/roman"
    readonly property string activityPath: runtimeDir + "/live-activity.json"
    readonly property string schemePath: homeDir + "/.local/state/caelestia/scheme.json"

    property var jobs: []
    readonly property bool hasJobs: jobs.length > 0
    property bool prevHasJobs: false
    property bool hiddenByUser: false
    property bool showCompletionToast: false

    onHasJobsChanged: {
        if (prevHasJobs && !hasJobs) {
            if (hiddenByUser) {
                showCompletionToast = true;
                completionTimer.restart();
            }
            hiddenByUser = false;
        }
        prevHasJobs = hasJobs;
    }

    Timer {
        id: completionTimer
        interval: 2500
        onTriggered: root.showCompletionToast = false
    }

    readonly property int averagePercent: {
        if (!hasJobs) return 0;
        let sum = 0;
        for (let i = 0; i < jobs.length; i++) {
            sum += (jobs[i].percent || 0);
        }
        return Math.round(sum / jobs.length);
    }

    property var colours: ({
        background: "0e0e0e",
        surfaceContainer: "1a1a1a",
        onSurface: "e6e6e6",
        onSurfaceVariant: "ababab",
        primary: "c6c6c6",
        surfaceVariant: "252525",
        outlineVariant: "484848"
    })

    function hexColor(key, fallback) {
        const val = colours && colours[key] ? colours[key] : fallback;
        return "#" + val;
    }

    FileView {
        id: activityFile
        path: root.activityPath
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const data = JSON.parse(text());
                root.jobs = Array.isArray(data.jobs) ? data.jobs : [];
            } catch (e) {
                root.jobs = [];
            }
        }
        onLoadFailed: root.jobs = []
    }

    FileView {
        id: showTriggerFile
        path: root.runtimeDir + "/live-activity-show"
        watchChanges: true
        onFileChanged: {
            root.hiddenByUser = false;
            reload();
        }
    }

    FileView {
        id: schemeFile
        path: root.schemePath
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const data = JSON.parse(text());
                if (data && data.colours) {
                    root.colours = data.colours;
                }
            } catch (e) {}
        }
    }

    component ZigzagProgress: Canvas {
        id: zz
        property real percent: 0
        property real phase: 0
        property bool active: true
        property real amplitude: 2.5
        property real lineThickness: 2.4

        NumberAnimation on phase {
            running: zz.active
            from: 0
            to: Math.PI * 2
            duration: 1400
            loops: Animation.Infinite
        }

        onPhaseChanged: requestPaint()
        onPercentChanged: requestPaint()
        onWidthChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            if (width <= 0 || height <= 0) return;

            const midY = height / 2 + 0.5;
            const amp = Math.min(amplitude, (height - 2) / 2);
            const freq = 0.45;
            const progress = Math.max(0.06, Math.min(1, percent / 100.0));
            const activeW = width * progress;

            // Remaining track (visible contrast so remaining distance is clear)
            ctx.beginPath();
            ctx.strokeStyle = root.hexColor("outlineVariant", "484848");
            ctx.lineWidth = lineThickness;
            ctx.lineCap = "round";
            ctx.moveTo(4, midY);
            ctx.lineTo(width - 4, midY);
            ctx.stroke();

            // Expressive zigzag/wave active progress
            ctx.beginPath();
            ctx.strokeStyle = root.hexColor("primary", "c6c6c6");
            ctx.lineWidth = lineThickness;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            const startX = 4;
            const endX = Math.max(startX + 4, activeW - 4);
            for (let x = startX; x <= endX; x += 3) {
                const taper = Math.min(1.0, (x - startX) / 14.0, (endX - x) / 14.0);
                const y = midY + Math.sin(x * freq - phase) * amp * Math.max(0, taper);
                if (x === startX) ctx.moveTo(x, y);
                else ctx.lineTo(x, y);
            }
            ctx.stroke();

            // Destination dot at the end of the track
            ctx.beginPath();
            ctx.fillStyle = root.hexColor("primary", "c6c6c6");
            ctx.arc(width - 4, midY, lineThickness * 1.1, 0, Math.PI * 2);
            ctx.fill();
        }
    }

    PanelWindow {
        id: overlayWindow

        // Glued flush to the top-right screen edge
        anchors {
            top: true
            right: true
        }
        margins {
            top: 2
            right: 24
        }

        implicitWidth: 380
        implicitHeight: hoverArea.containsMouse ? (expandedCard.implicitHeight + 12) : 20

        color: "transparent"
        exclusionMode: ExclusionMode.Normal
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "live-activity"

        visible: ((root.hasJobs && !root.hiddenByUser) || root.showCompletionToast) || container.opacity > 0.01

        MouseArea {
            id: hoverArea
            anchors.fill: parent
            hoverEnabled: true

            Item {
                id: container
                anchors.top: parent.top
                anchors.right: parent.right
                width: hoverArea.containsMouse ? 372 : 148
                height: hoverArea.containsMouse ? expandedCard.implicitHeight : 8
                y: hoverArea.containsMouse ? 4 : -1

                opacity: ((root.hasJobs && !root.hiddenByUser) || root.showCompletionToast) ? 1.0 : 0.0

                Behavior on width {
                    NumberAnimation { duration: 240; easing.type: Easing.OutBack; easing.overshoot: 0.75 }
                }
                Behavior on height {
                    NumberAnimation { duration: 240; easing.type: Easing.OutBack; easing.overshoot: 0.75 }
                }
                Behavior on y {
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }
                Behavior on opacity {
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }

                // Collapsed state: mask straight border underneath + tapered expressive zigzag
                Item {
                    anchors.top: parent.top
                    anchors.right: parent.right
                    width: 148
                    height: 8
                    opacity: hoverArea.containsMouse ? 0.0 : 1.0
                    visible: opacity > 0.01

                    Behavior on opacity {
                        NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: 1
                        color: root.hexColor("background", "0e0e0e")
                    }

                    ZigzagProgress {
                        anchors.fill: parent
                        percent: root.averagePercent
                        active: root.hasJobs && !hoverArea.containsMouse
                        amplitude: 2.0
                        lineThickness: 2.0
                    }
                }

                // Expanded state on hover: default card outlook with expressive zigzag progress
                Rectangle {
                    id: expandedCard
                    anchors.fill: parent
                    implicitHeight: contentCol.implicitHeight + 24
                    radius: 18
                    color: root.hexColor("surfaceContainer", "1a1a1a")
                    border.width: 1
                    border.color: root.hexColor("outlineVariant", "484848")
                    opacity: hoverArea.containsMouse ? 1.0 : 0.0
                    visible: opacity > 0.01
                    clip: true

                    Behavior on opacity {
                        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                    }

                    ColumnLayout {
                        id: contentCol
                        anchors {
                            left: parent.left
                            right: parent.right
                            top: parent.top
                            margins: 12
                        }
                        spacing: 10

                        // Minimal header with Hide button
                        RowLayout {
                            Layout.fillWidth: true
                            visible: root.hasJobs

                            Text {
                                Layout.fillWidth: true
                                text: root.showCompletionToast ? "Completed" : "Live Activity"
                                color: root.hexColor("onSurfaceVariant", "ababab")
                                font.pixelSize: 11
                                font.weight: Font.Medium
                            }

                            Rectangle {
                                width: 20
                                height: 20
                                radius: 10
                                color: hideMouse.containsMouse ? root.hexColor("surfaceVariant", "252525") : "transparent"

                                Text {
                                    anchors.centerIn: parent
                                    text: "—"
                                    color: root.hexColor("onSurfaceVariant", "ababab")
                                    font.pixelSize: 11
                                }

                                MouseArea {
                                    id: hideMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.hiddenByUser = true
                                }
                            }
                        }

                        Text {
                            visible: root.showCompletionToast && !root.hasJobs
                            text: "✓ Task completed"
                            color: root.hexColor("primary", "c6c6c6")
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }

                        Repeater {
                            model: root.jobs

                            delegate: ColumnLayout {
                                required property var modelData
                                Layout.fillWidth: true
                                spacing: 5

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    Text {
                                        Layout.fillWidth: true
                                        text: (modelData.app ? modelData.app + " · " : "") + (modelData.title || "Working...")
                                        color: root.hexColor("onSurface", "e6e6e6")
                                        font.pixelSize: 13
                                        font.weight: Font.DemiBold
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        visible: Boolean(modelData.speed)
                                        text: modelData.speed || ""
                                        color: root.hexColor("onSurfaceVariant", "ababab")
                                        font.pixelSize: 11
                                    }

                                    Text {
                                        text: (modelData.percent !== undefined ? modelData.percent : 0) + "%"
                                        color: root.hexColor("primary", "c6c6c6")
                                        font.pixelSize: 12
                                        font.weight: Font.Bold
                                    }

                                    // Pause/Resume button
                                    Rectangle {
                                        visible: modelData.id !== undefined
                                        width: 22
                                        height: 22
                                        radius: 11
                                        color: pauseMouse.containsMouse ? root.hexColor("surfaceVariant", "252525") : "transparent"

                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData.suspended ? "▶" : "⏸"
                                            color: root.hexColor("onSurfaceVariant", "ababab")
                                            font.pixelSize: 10
                                        }

                                        MouseArea {
                                            id: pauseMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                const act = modelData.suspended ? "resume" : "pause";
                                                Quickshell.execDetached([
                                                    "gdbus", "call", "--session",
                                                    "--dest", "org.kde.kuiserver",
                                                    "--object-path", "/JobViewServer",
                                                    "--method", "org.kde.JobViewServer.ControlJob",
                                                    String(modelData.id), act
                                                ]);
                                            }
                                        }
                                    }

                                    // Cancel button
                                    Rectangle {
                                        visible: modelData.id !== undefined
                                        width: 22
                                        height: 22
                                        radius: 11
                                        color: cancelMouse.containsMouse ? root.hexColor("surfaceVariant", "252525") : "transparent"

                                        Text {
                                            anchors.centerIn: parent
                                            text: "✕"
                                            color: root.hexColor("onSurfaceVariant", "ababab")
                                            font.pixelSize: 11
                                        }

                                        MouseArea {
                                            id: cancelMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                Quickshell.execDetached([
                                                    "gdbus", "call", "--session",
                                                    "--dest", "org.kde.kuiserver",
                                                    "--object-path", "/JobViewServer",
                                                    "--method", "org.kde.JobViewServer.ControlJob",
                                                    String(modelData.id), "cancel"
                                                ]);
                                            }
                                        }
                                    }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.message || ""
                                    color: root.hexColor("onSurfaceVariant", "ababab")
                                    font.pixelSize: 11
                                    elide: Text.ElideMiddle
                                    visible: text.length > 0
                                }

                                ZigzagProgress {
                                    Layout.fillWidth: true
                                    height: 10
                                    percent: modelData.percent || 0
                                    active: root.hasJobs && hoverArea.containsMouse
                                    amplitude: 2.5
                                    lineThickness: 2.4
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
