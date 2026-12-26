# Security Policy / 安全政策

## Supported Versions / 支援版本

| Version | Supported |
|---|---|
| `main` (latest) | Yes |

Only the latest commit on `main` and the most recent tagged release receive security fixes.
僅 `main` 分支最新狀態與最新版本提供安全修補。

## Reporting a Vulnerability / 通報安全漏洞

Please **do not** open a public GitHub issue for security vulnerabilities.
請**不要**直接以公開 GitHub Issue 通報安全漏洞。

Instead, report vulnerabilities privately through GitHub Private Vulnerability Reporting:

- **Private Advisory**: <https://github.com/thorughbred78ai-svg/omarchy-health-watch/security/advisories/new>

When reporting, please include:
- A clear description of the issue and potential impact
- Affected file(s), version/commit, and reproduction steps
- Any suggested fix or mitigation (optional)

通報時請盡可能附上問題說明、影響範圍、受影響檔案或 commit 與重現步驟。

### Response Timeline / 回覆時程

This is a personal open-source project maintained on a best-effort basis. We aim to acknowledge reports within **7 days** and provide a fix or mitigation plan as soon as practical.
本專案為個人開源維護，將盡力於 **7 天內** 確認收到通報，並視嚴重程度儘速提供修補或緩解方案。

## Scope & Security Design Notes / 範圍與安全設計說明

- **Local-only execution**: Runs locally via `systemd --user` with zero external network calls and zero AI/API tokens.
- **State & notifications**: Runtime state is stored under `~/.local/state/omarchy-health-watch/state.json` via atomic write (`0600`). Note that matched `journalctl -p err` message excerpts are forwarded to desktop notifications (`notify-send`) and stored in `state.json`.
- **Installer input validation**: `PLUGIN_ID` in `install.sh` and `uninstall.sh` is restricted to lowercase alphanumeric characters, `.`, `_`, and `-` (no `..`, no trailing `.`, no path separators).
- **Out of scope**: Issues caused by untrusted modifications to local `~/.config/omarchy-health-watch/config.json` or compromised user-session environments.
