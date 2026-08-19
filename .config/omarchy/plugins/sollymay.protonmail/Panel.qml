import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

Panel {
  id: root
  moduleName: "sollymay.protonmail"
  ipcTarget: "sollymay.protonmail"
  manageIpc: false

  readonly property string homeDir: Quickshell.env("HOME")
  readonly property string pluginDir: homeDir + "/.config/omarchy/plugins/sollymay.protonmail"
  readonly property string stateDir: homeDir + "/.local/state/omarchy/sollymay.protonmail"
  readonly property string configPath: stateDir + "/config.json"

  property string email: ""
  property string imapPassword: ""
  property string imapHost: "127.0.0.1"
  property int imapPort: 1143
  property bool settingsLoaded: false
  property bool settingsView: false

  property int unreadCount: 0
  property bool loading: false
  property string errorText: ""

  property string emailDraft: ""
  property string passwordDraft: ""
  property string hostDraft: "127.0.0.1"
  property string portDraft: "1143"

  readonly property bool configured: email !== "" && imapPassword !== ""
  readonly property color contentForeground: bar ? bar.foreground : Color.foreground
  readonly property string contentFontFamily: bar ? bar.fontFamily : Style.font.family

  readonly property string displayLabel: {
    if (!configured) return "✉"
    return unreadCount > 0 ? ("✉ " + unreadCount) : "✉"
  }

  function open() {
    if (configured) refresh()
    root.controller.show()
  }

  function close() {
    root.controller.hide()
  }

  function toggle() {
    if (root.opened) root.close()
    else root.open()
  }

  function ensureStateDir() {
    mkdirProc.running = true
  }

  function loadSettingsFromText(text) {
    var parsed = {}
    try { parsed = JSON.parse(text || "{}") } catch (e) { parsed = {} }
    if (typeof parsed.email === "string") root.email = parsed.email
    if (typeof parsed.password === "string") root.imapPassword = parsed.password
    if (typeof parsed.imapHost === "string") root.imapHost = parsed.imapHost
    if (typeof parsed.imapPort === "number") root.imapPort = parsed.imapPort
    root.settingsLoaded = true
    root.settingsView = root.email === ""
    if (root.configured) {
      emailDraft = root.email
      passwordDraft = ""
      hostDraft = root.imapHost
      portDraft = String(root.imapPort)
      refresh()
    } else {
      emailDraft = root.email
      passwordDraft = ""
      hostDraft = root.imapHost
      portDraft = String(root.imapPort)
    }
  }

  function persistSettings() {
    settingsFile.setText(JSON.stringify({
      email: root.email,
      password: root.imapPassword,
      imapHost: root.imapHost,
      imapPort: root.imapPort
    }, null, 2) + "\n")
    Qt.callLater(function() { chmodProc.running = true })
  }

  function saveSettings() {
    var trimmedEmail = emailDraft.trim()
    var trimmedPassword = passwordDraft.trim()
    var trimmedHost = hostDraft.trim() || "127.0.0.1"
    var trimmedPort = parseInt(portDraft) || 1143
    if (trimmedEmail === "") return
    root.email = trimmedEmail
    root.imapPassword = trimmedPassword
    root.imapHost = trimmedHost
    root.imapPort = trimmedPort
    root.settingsView = false
    root.errorText = ""
    persistSettings()
    refresh()
  }

  function clearSettings() {
    root.email = ""
    root.imapPassword = ""
    root.settingsView = true
    root.unreadCount = 0
    persistSettings()
  }

  function openProtonMail() {
    openUrlProc.command = ["xdg-open", "https://mail.proton.me"]
    openUrlProc.running = true
  }

  function refresh() {
    if (!root.configured) {
      root.settingsView = true
      return
    }
    if (fetchProc.running) return
    root.loading = true
    root.errorText = ""
    fetchProc.running = true
  }

  Component.onCompleted: {
    ensureStateDir()
    Qt.callLater(function() { configReload.reload() })
  }

  // ---- Processes ----

  Process {
    id: mkdirProc
    command: ["mkdir", "-p", root.stateDir]
  }

  Process {
    id: chmodProc
    command: ["chmod", "700", root.stateDir]
  }

  Process {
    id: fetchProc
    command: ["python3", root.pluginDir + "/get_unread.py"]
    stdout: StdioCollector {
      id: fetchOut
      waitForEnd: true
      onStreamFinished: {
        root.loading = false
        var raw = String(text || "").trim()
        if (raw === "") return
        try {
          var parsed = JSON.parse(raw)
          if (parsed.error) {
            root.errorText = parsed.error
          } else if (typeof parsed.count === "number") {
            root.unreadCount = parsed.count
            root.errorText = ""
          }
        } catch (e) {
          root.errorText = "Couldn't read response"
        }
      }
    }
    stderr: StdioCollector {
      id: fetchErr
      waitForEnd: true
    }
    onExited: function(exitCode) {
      root.loading = false
      if (exitCode !== 0 && root.errorText === "")
        root.errorText = "Script failed (exit " + exitCode + ")"
    }
  }

  Process {
    id: openUrlProc
  }

  Timer {
    id: refreshTimer
    interval: (root.settings && root.settings.refreshIntervalSec ? root.settings.refreshIntervalSec : 60) * 1000
    running: root.configured && !root.opened
    repeat: true
    onTriggered: root.refresh()
  }

  Timer {
    id: openRefreshTimer
    interval: 30 * 1000
    running: root.opened && root.configured
    repeat: true
    onTriggered: root.refresh()
  }

  FileView {
    id: configReload
    path: root.configPath
    watchChanges: false
    atomicWrites: true
    printErrors: false
    onLoaded: root.loadSettingsFromText(text())
    onLoadFailed: root.loadSettingsFromText("")
  }

  FileView {
    id: settingsFile
    path: root.configPath
    watchChanges: false
    atomicWrites: true
    printErrors: false
  }

  // ---- Bar button ----

  BarWidget {
    id: barWidget
    moduleName: "sollymay.protonmail"
    implicitWidth: button.implicitWidth
    implicitHeight: button.implicitHeight

    readonly property bool opened: root.opened

    function open() { root.open() }
    function close() { root.close() }
    function togglePanel() { root.toggle() }

    WidgetButton {
      id: button
      anchors.fill: parent
      bar: root.bar
      text: root.displayLabel
      tooltipText: root.configured
        ? (root.unreadCount > 0 ? root.unreadCount + " unread emails" : "No unread emails")
        : "Proton Mail (not configured)"
      horizontalMargin: 8.75
      verticalPadding: 8.75

      onPressed: function(b) {
        if (b === Qt.MiddleButton) root.refresh()
        else if (b === Qt.RightButton) root.openProtonMail()
        else root.toggle()
      }
    }

    IpcHandler {
      target: "sollymay.protonmail"
      function refresh(): void { root.refresh() }
      function open(): void { root.open() }
      function close(): void { root.close() }
      function show(): void { root.open() }
      function hide(): void { root.close() }
      function toggle(): void { root.toggle() }
    }
  }

  // ---- Panel ----

  KeyboardPanel {
    id: panel
    anchorItem: barWidget.button
    owner: barWidget
    bar: root.bar
    open: root.opened
    focusTarget: keyCatcher
    contentWidth: panel.fittedContentWidth(Style.space(340))
    contentHeight: panel.fittedContentHeight(contentColumn.implicitHeight)

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      blocked: emailField.activeFocus || passwordField.activeFocus || hostField.activeFocus || portField.activeFocus
      onCloseRequested: root.close()
      onMoveRequested: function(dx, dy) {}
      onActivateRequested: {
        if (emailField.activeFocus || passwordField.activeFocus || hostField.activeFocus || portField.activeFocus)
          root.saveSettings()
      }

      Flickable {
        id: scroll
        anchors.fill: parent
        contentWidth: width
        contentHeight: contentColumn.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height

        Column {
          id: contentColumn
          width: parent.width
          spacing: Style.spacing.lg

          // Header
          Item {
            width: parent.width
            height: titleColumn.implicitHeight

            Column {
              id: titleColumn
              anchors.left: parent.left
              anchors.top: parent.top
              anchors.right: actionsRow.left
              anchors.rightMargin: Style.spacing.sm
              spacing: 2

              Row {
                spacing: Style.spacing.xs
                Text {
                  text: "✉"
                  color: Color.accent
                  font.family: root.contentFontFamily
                  font.pixelSize: Style.font.title
                }
                Text {
                  text: "Proton Mail"
                  font.bold: true
                  font.family: root.contentFontFamily
                  font.pixelSize: Style.font.title
                  color: root.contentForeground
                }
              }

              Text {
                width: parent.width
                text: root.settingsView ? "SETTINGS"
                  : root.loading && root.unreadCount === 0 ? "LOADING…"
                  : root.configured ? ("INBOX · " + root.unreadCount + (root.unreadCount === 1 ? " UNREAD" : " UNREADS"))
                  : "NOT CONFIGURED"
                elide: Text.ElideRight
                color: Qt.darker(root.contentForeground, 1.4)
                font.family: root.contentFontFamily
                font.pixelSize: Style.font.caption
              }
            }

            Row {
              id: actionsRow
              anchors.right: parent.right
              anchors.verticalCenter: titleColumn.verticalCenter
              spacing: Style.spacing.sm

              PanelActionButton {
                iconText: root.settingsView ? "✕" : "󰒓"
                tooltipText: root.settingsView ? "Close settings (Esc)" : "Settings"
                foreground: root.contentForeground
                onClicked: root.settingsView = !root.settingsView
              }
            }
          }

          PanelSeparator { foreground: root.contentForeground }

          // Error display
          Text {
            width: parent.width
            visible: root.errorText !== ""
            text: root.errorText
            wrapMode: Text.WordWrap
            color: Color.urgent
            font.family: root.contentFontFamily
            font.pixelSize: Style.font.bodySmall
          }

          // Settings view
          Column {
            width: parent.width
            visible: root.settingsView
            height: visible ? implicitHeight : 0
            spacing: Style.spacing.md

            PanelSectionHeader {
              text: "ACCOUNT"
              foreground: root.contentForeground
              fontFamily: root.contentFontFamily
            }

            Text {
              width: parent.width
              text: "Enter your Proton Mail address and Bridge IMAP password (from protonmail-bridge)."
              wrapMode: Text.WordWrap
              color: Qt.darker(root.contentForeground, 1.3)
              font.family: root.contentFontFamily
              font.pixelSize: Style.font.bodySmall
            }

            TextField {
              id: emailField
              width: parent.width
              activeFocusOnTab: false
              placeholderText: "email@proton.me"
              text: root.emailDraft
              onTextChanged: root.emailDraft = text
              onAccepted: passwordField.forceActiveFocus()
            }

            TextField {
              id: passwordField
              width: parent.width
              password: true
              activeFocusOnTab: false
              placeholderText: "Bridge IMAP password"
              text: root.passwordDraft
              onTextChanged: root.passwordDraft = text
              onAccepted: root.saveSettings()
            }

            PanelSectionHeader {
              text: "IMAP SERVER"
              foreground: root.contentForeground
              fontFamily: root.contentFontFamily
            }

            Row {
              width: parent.width
              spacing: Style.spacing.sm

              TextField {
                id: hostField
                width: parent.width * 0.65
                activeFocusOnTab: false
                placeholderText: "127.0.0.1"
                text: root.hostDraft
                onTextChanged: root.hostDraft = text
              }

              TextField {
                id: portField
                width: parent.width * 0.35 - Style.spacing.sm
                activeFocusOnTab: false
                placeholderText: "1143"
                text: root.portDraft
                onTextChanged: root.portDraft = text
                onAccepted: root.saveSettings()
              }
            }

            Row {
              spacing: Style.spacing.sm

              PanelActionButton {
                text: "Save"
                enabled: root.emailDraft.trim() !== ""
                onClicked: root.saveSettings()
              }

              PanelActionButton {
                text: "Remove"
                visible: root.configured
                onClicked: root.clearSettings()
              }
            }
          }

          // Info view (when configured, not in settings)
          Column {
            width: parent.width
            visible: !root.settingsView && root.configured
            height: visible ? implicitHeight : 0
            spacing: Style.spacing.md

            PanelActionButton {
              text: "Open Proton Mail"
              width: parent.width
              onClicked: root.openProtonMail()
            }

            PanelActionButton {
              text: "Refresh"
              width: parent.width
              onClicked: root.refresh()
            }
          }
        }
      }
    }
  }
}
