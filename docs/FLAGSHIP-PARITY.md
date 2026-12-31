# Flagship parity (Batch C, 2026-12-31) — omarchy-health-watch

Creator: HHHuang. License: MIT.

- Omarchy bar widget (QML) + CLI: follows the desktop/bar theme;
  no web UI, so no Primer web theme or AI card is injected (logic
  unchanged). Zero-token design: no AI inference at all — AI status
  is cannot_judge/not-applicable, never fabricated.
- Six-language: partial translation (summary stubs ja/ko/fr/de + card/main
  copy where a UI exists), labelled; untranslated stays zh-TW/en.
- Evidence classes: observed/satellite/model/registry/statistics/
  cannot_judge. PMTiles only where GIS-applicable; otherwise declared
  cannot_judge, never fabricated.
- Offline: local/static parts work offline as stated in README;
  CDN/tiles/upstream realtime data need connectivity; stale/missing
  offline data is not a safety conclusion (cannot_judge != safe).
- Screenshot: docs/screenshot.png (see README; retaken only where a
  local service UI exists in this batch).
- Not committed/pushed pending Frank confirmation.
