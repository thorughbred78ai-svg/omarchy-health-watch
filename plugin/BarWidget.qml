import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "thoroughbred78.health-watch"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  readonly property string homeDir: Quickshell.env("HOME") || ""
  readonly property string statePath: homeDir + "/.local/state/omarchy-health-watch/state.json"

  property string healthLevel: "unknown"
  property string lastRunAt: ""
  property var summary: null
  property var activeAlerts: []
  property var recentAlerts: []
  property bool popupOpen: false
  property bool hovered: false

  readonly property int badgeCount: {
    var activeLen = Array.isArray(activeAlerts) ? activeAlerts.length : 0
    if (activeLen > 0) return activeLen
    return (healthLevel === "warn" || healthLevel === "crit") && Array.isArray(recentAlerts) ? recentAlerts.length : 0
  }

  readonly property color dotColor: {
    if (healthLevel === "crit") return "#f87171"
    if (healthLevel === "warn") return "#fbbf24"
    if (healthLevel === "ok") return "#4ade80"
    return Commons.Color.muted
  }

  function close() { popupOpen = false }

  function safeStr(v, maxLen) {
    var s = String(v === undefined || v === null ? "" : v).replace(/[\r\n\t]+/g, " ").trim()
    return s.length > maxLen ? s.slice(0, maxLen) + "…" : s
  }

  function fmtNum(v, decimals) {
    var n = Number(v)
    if (!isFinite(n)) return "-"
    return Commons.I18n.formatNumber(n, decimals)
  }

  function levelLabel() {
    if (healthLevel === "crit") return strings.t("level.crit")
    if (healthLevel === "warn") return strings.t("level.warn")
    if (healthLevel === "ok") return strings.t("level.ok")
    return strings.t("level.unknown")
  }

  function applyState(raw) {
    try {
      var data = JSON.parse(String(raw || ""))
      if (!data || typeof data !== "object") return
      var lvl = String(data.health_level || (data.initialized ? "ok" : "unknown"))
      if (lvl !== "ok" && lvl !== "warn" && lvl !== "crit") lvl = "unknown"
      healthLevel = lvl
      lastRunAt = safeStr(data.last_run_at || "", 32)
      summary = (data.last_summary && typeof data.last_summary === "object") ? data.last_summary : null
      activeAlerts = Array.isArray(data.active_alerts) ? data.active_alerts.slice(0, 10) : []
      recentAlerts = Array.isArray(data.recent_alerts) ? data.recent_alerts.slice(-5).reverse() : []
    } catch (e) {
      healthLevel = "unknown"
      summary = null
      activeAlerts = []
      recentAlerts = []
    }
  }

  function runHelper(args) {
    if (root.bar && root.bar.run) {
      root.bar.run(args)
    }
  }

  Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  FileView {
    id: stateFile
    path: root.statePath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.applyState(text())
    onLoadFailed: {
      root.healthLevel = "unknown"
      root.summary = null
      root.activeAlerts = []
      root.recentAlerts = []
    }
  }

  component PlainText: Text {
    textFormat: Text.PlainText
    color: Commons.Color.popups.text
    font.family: Style.font.family
  }

  Item {
    id: button
    anchors.fill: parent
    implicitWidth: row.implicitWidth + Style.space(10)
    implicitHeight: Style.bar.statusSlot

    Rectangle {
      anchors.fill: parent
      anchors.topMargin: Style.space(3)
      anchors.bottomMargin: Style.space(3)
      radius: Style.space(6)
      color: Commons.Color.foreground
      opacity: root.popupOpen ? 0.14 : (root.hovered ? 0.08 : 0)
      Behavior on opacity {
        NumberAnimation {
          duration: Style.duration(120)
          easing.type: Easing.OutCubic
        }
      }
    }

    Row {
      id: row
      anchors.centerIn: parent
      spacing: Style.space(4)

      Rectangle {
        width: Style.space(9)
        height: Style.space(9)
        radius: width / 2
        anchors.verticalCenter: parent.verticalCenter
        color: root.dotColor
        Behavior on color {
          ColorAnimation {
            duration: Style.duration(180)
            easing.type: Easing.OutCubic
          }
        }
      }

      Text {
        visible: root.badgeCount > 0
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: Commons.I18n.formatNumber(root.badgeCount)
        color: root.dotColor
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        font.bold: true
      }
    }

    MouseArea {
      anchors.fill: parent
      hoverEnabled: true
      acceptedButtons: Qt.LeftButton | Qt.RightButton
      onEntered: root.hovered = true
      onExited: root.hovered = false
      onClicked: function(mouse) {
        if (mouse.button === Qt.RightButton) {
          root.runHelper(root.homeDir + "/.local/bin/omarchy-health-watch")
          stateFile.reload()
        } else {
          root.popupOpen = !root.popupOpen
        }
      }
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(340))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(8)

      // Header row
      Row {
        width: parent.width
        spacing: Style.space(8)

        Rectangle {
          width: Style.space(10)
          height: Style.space(10)
          radius: width / 2
          anchors.verticalCenter: parent.verticalCenter
          color: root.dotColor
        }

        PlainText {
          text: strings.t("title")
          font.pixelSize: Style.font.subtitle
          font.bold: true
          anchors.verticalCenter: parent.verticalCenter
        }

        PlainText {
          text: root.levelLabel()
          color: root.dotColor
          font.pixelSize: Style.font.caption
          font.bold: true
          anchors.verticalCenter: parent.verticalCenter
        }
      }

      PlainText {
        visible: root.lastRunAt !== ""
        text: strings.t("updated").arg(root.lastRunAt.replace("T", " "))
        color: Commons.Color.muted
        font.pixelSize: Style.font.caption
      }

      PlainText {
        visible: !root.summary
        width: parent.width
        wrapMode: Text.WordWrap
        text: strings.t("hint.missing")
        color: Commons.Color.muted
        font.pixelSize: Style.font.caption
      }

      // Metrics summary
      Column {
        visible: !!root.summary
        width: parent.width
        spacing: Style.space(4)

        readonly property var s: root.summary || ({})
        readonly property var sens: s.sensors || ({})
        readonly property var mem: s.memory || ({})
        readonly property var psi: s.psi || ({})
        readonly property var btrfs: s.btrfs || ({})
        readonly property var disk0: (Array.isArray(s.disks) && s.disks.length > 0) ? s.disks[0] : null
        readonly property int failedSys: Array.isArray(s.failed_system) ? s.failed_system.length : 0
        readonly property int failedUsr: Array.isArray(s.failed_user) ? s.failed_user.length : 0

        PlainText {
          width: parent.width
          wrapMode: Text.WordWrap
          font.pixelSize: Style.font.caption
          text: strings.t("metrics.cpu_fan")
            .arg(root.fmtNum(parent.sens.cpu_max_c, 0))
            .arg(root.fmtNum(parent.sens.nvme_max_c, 1))
            .arg(parent.sens.fan1_rpm !== null && parent.sens.fan1_rpm !== undefined ? Commons.I18n.formatNumber(parent.sens.fan1_rpm) : "-")
        }

        PlainText {
          width: parent.width
          wrapMode: Text.WordWrap
          font.pixelSize: Style.font.caption
          text: strings.t("metrics.mem")
            .arg(root.fmtNum(parent.mem.mem_avail_gib, 1))
            .arg(root.fmtNum(parent.mem.mem_total_gib, 1))
            .arg(root.fmtNum(parent.mem.mem_avail_pct, 1))
        }

        PlainText {
          width: parent.width
          wrapMode: Text.WordWrap
          font.pixelSize: Style.font.caption
          text: strings.t("metrics.swap")
            .arg(root.fmtNum(parent.mem.swap_used_gib, 1))
            .arg(root.fmtNum(parent.mem.swap_total_gib, 1))
            .arg(root.fmtNum(parent.mem.swap_used_pct, 1))
        }

        PlainText {
          width: parent.width
          wrapMode: Text.WordWrap
          font.pixelSize: Style.font.caption
          text: strings.t("metrics.psi")
            .arg(root.fmtNum(parent.psi.cpu ? parent.psi.cpu.some_avg60 : 0, 1))
            .arg(root.fmtNum(parent.psi.memory ? parent.psi.memory.some_avg60 : 0, 1))
            .arg(root.fmtNum(parent.psi.io ? parent.psi.io.some_avg60 : 0, 1))
        }

        PlainText {
          visible: !!parent.disk0
          width: parent.width
          wrapMode: Text.WordWrap
          font.pixelSize: Style.font.caption
          text: parent.disk0 ? strings.t("metrics.disk")
            .arg(root.safeStr(parent.disk0.mount, 24))
            .arg(root.fmtNum(parent.disk0.used_pct, 0))
            .arg(root.fmtNum(parent.disk0.avail_gib, 1)) : ""
        }

        PlainText {
          visible: parent.btrfs.alloc_pct !== undefined
          width: parent.width
          wrapMode: Text.WordWrap
          font.pixelSize: Style.font.caption
          text: strings.t("metrics.btrfs")
            .arg(root.fmtNum(parent.btrfs.alloc_pct, 1))
            .arg(root.fmtNum(parent.btrfs.free_est_gib, 1))
        }

        PlainText {
          width: parent.width
          font.pixelSize: Style.font.caption
          color: (parent.failedSys + parent.failedUsr) > 0 ? "#fbbf24" : Commons.Color.muted
          text: strings.t("metrics.failed")
            .arg(Commons.I18n.formatNumber(parent.failedSys))
            .arg(Commons.I18n.formatNumber(parent.failedUsr))
        }
      }

      // Active alerts
      Column {
        visible: root.activeAlerts.length > 0
        width: parent.width
        spacing: Style.space(4)

        PlainText {
          text: strings.t("section.active")
          font.pixelSize: Style.font.body
          font.bold: true
        }

        Repeater {
          model: root.activeAlerts
          delegate: Rectangle {
            required property var modelData
            width: column.width
            implicitHeight: itemCol.implicitHeight + Style.space(8)
            radius: Style.space(4)
            color: modelData.urgency === "critical" ? "#26f87171" : "#22fbbf24"

            Column {
              id: itemCol
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.verticalCenter: parent.verticalCenter
              anchors.margins: Style.space(6)
              spacing: Style.space(2)

              PlainText {
                width: parent.width
                wrapMode: Text.WordWrap
                font.pixelSize: Style.font.caption
                font.bold: true
                text: root.safeStr(modelData.title, 80)
              }

              PlainText {
                width: parent.width
                wrapMode: Text.WordWrap
                color: Commons.Color.muted
                font.pixelSize: Style.font.caption
                text: root.safeStr(modelData.body, 140)
              }
            }
          }
        }
      }

      // Recent alerts
      Column {
        visible: root.recentAlerts.length > 0
        width: parent.width
        spacing: Style.space(4)

        PlainText {
          text: strings.t("section.recent")
          font.pixelSize: Style.font.body
          font.bold: true
        }

        Repeater {
          model: root.recentAlerts
          delegate: Column {
            required property var modelData
            width: column.width
            spacing: Style.space(1)

            PlainText {
              width: parent.width
              wrapMode: Text.WordWrap
              font.pixelSize: Style.font.caption
              font.bold: true
              color: modelData.urgency === "critical" ? "#f87171" : Commons.Color.popups.text
              text: "[" + root.safeStr(modelData.time, 20) + "] " + root.safeStr(modelData.title, 80)
            }

            PlainText {
              width: parent.width
              wrapMode: Text.WordWrap
              color: Commons.Color.muted
              font.pixelSize: Style.font.caption
              text: root.safeStr(modelData.body, 140)
            }
          }
        }
      }

      PlainText {
        visible: !!root.summary && root.activeAlerts.length === 0 && root.recentAlerts.length === 0
        width: parent.width
        wrapMode: Text.WordWrap
        text: strings.t("none")
        color: Commons.Color.muted
        font.pixelSize: Style.font.caption
      }

      // Action buttons
      Row {
        width: parent.width
        spacing: Style.space(8)

        Rectangle {
          id: refreshBtn
          property bool btnHovered: false
          implicitWidth: refreshText.implicitWidth + Style.space(16)
          implicitHeight: Style.space(26)
          radius: Style.space(5)
          color: btnHovered ? "#33ffffff" : "#1affffff"

          PlainText {
            id: refreshText
            anchors.centerIn: parent
            text: strings.t("action.refresh")
            font.pixelSize: Style.font.caption
            font.bold: true
          }

          MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: refreshBtn.btnHovered = true
            onExited: refreshBtn.btnHovered = false
            onClicked: root.runHelper(root.homeDir + "/.local/bin/omarchy-health-watch")
          }
        }

        Rectangle {
          id: ackBtn
          visible: root.recentAlerts.length > 0
          property bool btnHovered: false
          implicitWidth: ackText.implicitWidth + Style.space(16)
          implicitHeight: Style.space(26)
          radius: Style.space(5)
          color: btnHovered ? "#33ffffff" : "#1affffff"

          PlainText {
            id: ackText
            anchors.centerIn: parent
            text: strings.t("action.ack")
            font.pixelSize: Style.font.caption
          }

          MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: ackBtn.btnHovered = true
            onExited: ackBtn.btnHovered = false
            onClicked: root.runHelper(root.homeDir + "/.local/bin/omarchy-health-watch --ack")
          }
        }
      }
    }
  }
}
