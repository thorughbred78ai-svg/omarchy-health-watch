# Taiwan Omarchy Health Watch — Catch desktop slowdowns with zero tokens

> **Maintenance status: frozen / 維護狀態：凍結。** No new features; security/dependency fixes only. For active development see [thorughbred78ai-svg.github.io](https://github.com/thorughbred78ai-svg/thorughbred78ai-svg.github.io) (project showcase). 本專案已凍結新功能，僅修安全與依賴問題；現役開發請見 [thorughbred78ai-svg.github.io](https://github.com/thorughbred78ai-svg/thorughbred78ai-svg.github.io)。


<a id="english"></a>

> **Pain point:** Linux desktops slow down without telling you why. This zero-token local monitor watches health every 60 seconds and alerts in the status bar — no cloud, no AI quota.

[English](#english) | [繁體中文](#zh-tw)

**One-line install:** `git clone https://github.com/thorughbred78ai-svg/omarchy-health-watch && cd omarchy-health-watch && ./install.sh`

**Ecosystem:** [Taiwan GIS AI](https://github.com/thorughbred78ai-svg/taiwan-gis-ai) · [Gov Data MCP](https://github.com/thorughbred78ai-svg/taiwan-gov-data-mcp) · [Showcase](https://thorughbred78ai-svg.github.io/)

![omarchy-health-watch CLI status screenshot](docs/screenshot.png)

---

<a id="zh-tw"></a>

# omarchy-health-watch

English | [繁體中文](README.zh-TW.md)

Zero-token, lightweight local health monitor and Omarchy bar status widget. It runs entirely with native Linux / systemd / Omarchy tools—no API keys, no cloud services, and no AI quota usage—to keep your desktop responsive and alert you immediately when anomalies occur.

## Features

### 1. Local Health Monitor (`bin/omarchy-health-watch`)
Runs via a `systemd --user` timer every 60 seconds (`Nice=15`, `IOSchedulingClass=idle`, `MemoryMax=64M`, ~86ms CPU / ~14 MiB peak RAM per run):

- **Coredump watcher**: Tracks `coredumpctl` timestamps and emits critical desktop notifications on new crashes (`SIGABRT`, `SIGSEGV`, etc.).
- **Failed systemd units**: Monitors both system and `--user` units, notifies on new failures, and clears cooldowns upon recovery.
- **Journal error watcher**: Incrementally scans `journalctl -p err` via `--after-cursor` and escalates high-signal keywords (`oom-kill`, `i/o error`, `btrfs`, `nvme`, `refusing`, `segfault`, etc.) to `critical`.
- **PSI pressure stalls**: Reads `/proc/pressure/{cpu,memory,io}` `avg60` and requires consecutive hits before alerting to avoid transient spikes.
- **Memory & Swap / zram**: Alerts when available RAM drops below threshold (listing top 3 RSS processes) or swap/zram usage climbs high.
- **Temperature & Fan sanity**: Uses `sensors -j` to watch CPU/NVMe temperatures and alerts if CPU stays hot while ThinkPad `fan1` reports `0 RPM`.
- **Disk & Btrfs health**: Monitors filesystem usage (deduplicated by mount source so `/` and `/home` on the same volume don't double-alert) and Btrfs allocation/free space pressure.
- **Deduplication & cooldowns**: Per-alert cooldown windows and sustain counters prevent notification spam.

### 2. Omarchy Bar Status Widget (`plugin/`)
Zero-timer QML bar widget that watches `~/.local/state/omarchy-health-watch/state.json` via `Quickshell.Io` `FileView`:

- **Status dot**: Green (`ok`), Amber (`warn`), Red (`crit`), with an alert count badge only when issues or unacknowledged recent alerts exist.
- **Left click**: Opens a `PopupCard` showing the latest metrics snapshot, active issues, recent alerts, **Check Now**, and **Clear Alerts** (`--ack`) buttons.
- **Right click**: Runs an immediate check and reloads the state file.
- **Safe & localized**: Renders all dynamic text with `Text.PlainText`, includes `en` and `zh-TW` translations (`plugin/i18n/`), and requires no network access.

## Requirements

- Arch Linux / Omarchy (for the bar widget; the CLI monitor works on most systemd Linux distros)
- Python 3 (standard library only — no `pip` dependencies)
- `notify-send` (`libnotify`), `systemd`, `journalctl`, `coredumpctl`
- Optional: `lm_sensors` (`sensors`), `btrfs-progs` (`btrfs`)

## Installation

```bash
git clone https://github.com/thorughbred78ai-svg/omarchy-health-watch.git
cd omarchy-health-watch
chmod +x install.sh uninstall.sh
./install.sh
```

Options:

- `SKIP_PLUGIN=1 ./install.sh` — install only the CLI monitor and systemd timer.
- `PLUGIN_ID=yourname.health-watch ./install.sh` — install the bar widget under a custom plugin ID.

## Usage

```bash
omarchy-health-watch --status        # Show current health snapshot
omarchy-health-watch --dry-run       # Evaluate checks without sending notifications or saving state
omarchy-health-watch --test-notify   # Send a test desktop notification
omarchy-health-watch --ack           # Acknowledge recent alerts for the bar indicator
omarchy-health-watch --init          # Reset baseline cursors without alerting on past events
```

## Configuration

Edit `~/.config/omarchy-health-watch/config.json` (copied from [config/config.example.json](config/config.example.json)) to adjust thresholds, cooldown seconds, sustain counts, monitored mount paths, and journal keyword/ignore rules. Changes take effect on the next 60-second run.

## Uninstall

```bash
./uninstall.sh
```

## Privacy & Security

- Contains **no API keys, tokens, credentials, or telemetry**.
- Runtime state (`~/.local/state/omarchy-health-watch/state.json`) stays strictly local and is excluded via `.gitignore`.
- No network requests are made by either the Python monitor or the QML bar widget.

## License

[MIT](LICENSE)

---

## Offline behaviour / 離線行為

- 繁體中文：CLI 監測與狀態列 widget 只讀取本機 systemd/journal//proc 等狀態，不連雲端、不需 API 金鑰，斷網不影響監測與告警（桌面通知仍需本機通知服務）。
- English: The CLI monitor and bar widget only read local systemd/journal//proc state: no cloud, no API keys, and losing the network does not affect monitoring or alerts (desktop notifications still need the local notification service).

## Batch C flagship parity / 旗艦比照改版 (2026-12-31, unreleased / 未發布)

- 本套為 Omarchy 狀態列 QML widget + CLI，跟隨桌面主題，無 web UI，
  故不注入 Primer web 主題/AI 卡（邏輯不改）。零 token 設計：完全
  不做 AI 推論，AI 狀態明示 cannot_judge/不適用，不假造。
- 六語：README ja/ko/fr/de 摘要存根（部分翻譯）；widget i18n 維持
  既有 en/zh-TW，未譯如實標示。
- 證據/PMTiles：非 GIS 服務，明示 cannot_judge（見 docs/FLAGSHIP-PARITY.md）。
- 離線：本機監控完全離線運作，無 CDN/上游依賴。
- MIT · HHHuang。無密鑰、無個資。


Dual-licensed under MIT OR Apache-2.0; see `LICENSE` and `LICENSE-APACHE`. 本專案採 MIT OR Apache-2.0 雙授權。
