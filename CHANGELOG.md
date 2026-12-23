# Changelog

## 2026-12-23 — production documentation & tooling

- Add **AirDrop speed** guidance: the previously reported ~217 kB/s transfers
  were traced to a wrong learned country code and AP channel overlap, not a
  driver limit. Documents the `itlwm_cc` boot-arg fix, 149/44 channel rules,
  and signal checks.
- Add `tools/doctor.sh`: read-only health check (driver loaded, `awdl0`
  active, `-itlawdl` present, country/channel when run with sudo).
- Mark the firmware-only dwell build as the recommended starting point.
- Add `.gitignore` for build products.
- Restore firmware sources (`iwm-9000-46`, `if_iwmreg.h`, etc.) that were
  deleted from the working tree by an unrelated workspace cleanup.
- No code or artifact changes; `artifacts/SHA256SUMS` verified unchanged.

## 2025-11-25 — initial publish

- Publish Intel 9560 native Wi-Fi and AirDrop source (dwell patch on
  Eric-AirportItlwm) with prebuilt kext archives and checksums.
