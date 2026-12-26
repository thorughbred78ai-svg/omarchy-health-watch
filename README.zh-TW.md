# omarchy-health-watch

[English](README.md) | 繁體中文

專為 Omarchy 設計的 **0-token** 輕量級本機健康監控服務與狀態列燈號插件。完全使用 Linux / systemd / Omarchy 原生工具運作，不需要 API 金鑰、不連網、不消耗任何 AI 額度，協助維持系統流暢並在異常發生時即時示警。

## 功能特色

### 1. 本機健康監控守護（`bin/omarchy-health-watch`）
透過 `systemd --user` timer 每 60 秒執行一次（`Nice=15`、`IOSchedulingClass=idle`、`MemoryMax=64M`，單次實測約 CPU 86ms／記憶體峰值 14 MiB）：

- **Coredump 崩潰偵測**：追蹤 `coredumpctl` 游標，新出現 `SIGABRT`、`SIGSEGV` 等核心傾印時發送 `critical` 桌面通知。
- **Failed systemd 服務**：同時檢查系統與 `--user` units，新失敗立即通知，恢復後自動清除冷卻。
- **Journal 錯誤增量掃描**：透過 `journalctl -p err --after-cursor` 增量檢查，遇到關鍵字（`oom-kill`、`i/o error`、`btrfs`、`nvme`、`refusing`、`segfault` 等）自動升格為 `critical`。
- **PSI 卡頓壓力**：讀取 `/proc/pressure/{cpu,memory,io}` 的 `avg60`，需連續達標才示警，避免短暫峰值誤報。
- **記憶體與 Swap / zram**：可用 RAM 低於門檻時附上 RSS 佔用前 3 大程序，並監控 Swap/zram 使用比例。
- **溫度與風扇健康檢查**：透過 `sensors -j` 追蹤 CPU／NVMe 溫度，若 CPU 高溫卻持續偵測到 ThinkPad `fan1` 為 `0 RPM` 會發出警告。
- **磁碟與 Btrfs 空間**：監控磁碟使用率（同一裝置自動去重，不重複報 `/` 與 `/home`）及 Btrfs chunk 配置與預估可用空間。
- **通知去重與冷卻**：支援每種異常獨立冷卻時間與連續命中計數，避免通知洗版。

### 2. Omarchy 狀態列燈號插件（`plugin/`）
使用 `Quickshell.Io` 的 `FileView` 直接監聽 `~/.local/state/omarchy-health-watch/state.json`，**不額外建立 Timer 或背景程序**：

- **燈號狀態**：綠燈（正常）、黃燈（注意／近期事件）、紅燈（嚴重異常），僅在異常或未確認告警時顯示件數徽章。
- **左鍵點擊**：展開 `PopupCard`，檢視最新系統快照、目前異常、近期告警，並提供「**立即檢查**」與「**清除提醒**（`--ack`）」按鈕。
- **右鍵點擊**：立即執行一次檢查並重新載入狀態檔。
- **安全性與多語系**：所有動態文字皆使用 `Text.PlainText`，內建繁體中文與英文語系（`plugin/i18n/`），零網路存取。

## 系統需求

- Arch Linux / Omarchy（狀態列插件需要 Omarchy Shell；命令列監控可用於多數 systemd Linux 發行版）
- Python 3（僅使用標準庫，免裝 `pip` 套件）
- `notify-send`（`libnotify`）、`systemd`、`journalctl`、`coredumpctl`
- 選用：`lm_sensors`（`sensors`）、`btrfs-progs`（`btrfs`）

## 安裝方式

```bash
git clone https://github.com/thorughbred78ai-svg/omarchy-health-watch.git
cd omarchy-health-watch
chmod +x install.sh uninstall.sh
./install.sh
```

選用環境變數：

- `SKIP_PLUGIN=1 ./install.sh`：只安裝本機監控腳本與 systemd timer，不安裝狀態列插件。
- `PLUGIN_ID=yourname.health-watch ./install.sh`：使用自訂 plugin ID 安裝狀態列插件。

## 常用指令

```bash
omarchy-health-watch --status        # 查看目前系統健康快照
omarchy-health-watch --dry-run       # 模擬評估（不發通知、不寫入狀態）
omarchy-health-watch --test-notify   # 發送測試桌面通知
omarchy-health-watch --ack           # 清除狀態列近期告警提醒
omarchy-health-watch --init          # 重新對齊游標基準（不補發舊事件）
```

## 設定調整

編輯 `~/.config/omarchy-health-watch/config.json`（由 [config/config.example.json](config/config.example.json) 複製而來），即可調整各指標門檻、冷卻秒數、連續命中次數、磁碟掛載點與日誌關鍵字／忽略規則，下一輪 60 秒檢查會自動套用。

## 移除方式

```bash
./uninstall.sh
```

## 隱私與安全性

- **不包含任何 API 金鑰、Token、憑證或遙測程式**。
- 執行狀態（`~/.local/state/omarchy-health-watch/state.json`）僅保存在本機，並已透過 `.gitignore` 排除。
- 監控腳本與狀態列插件皆不發出任何網路請求。

## 授權條款

採用 [MIT License](LICENSE) 授權。
